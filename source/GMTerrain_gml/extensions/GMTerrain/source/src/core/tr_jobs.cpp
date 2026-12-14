#include "tr_jobs.h"

#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wold-style-cast"
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wunused-function"
#pragma GCC diagnostic ignored "-Wmissing-field-initializers"
#elif defined(_MSC_VER)
#pragma warning(push)
#pragma warning(disable : 4100 4191 4505 4996)
#endif
#include "gmjobs.h"
#include "gmjobs_local.h"
#if defined(__clang__) || defined(__GNUC__)
#pragma GCC diagnostic pop
#elif defined(_MSC_VER)
#pragma warning(pop)
#endif

#include <vector>

namespace gmterrain
{
namespace
{

bool gAllowed = true;
std::vector<std::weak_ptr<Task>> gTasks; // the game's thread only

const gmjobs_table* outside() { return gAllowed ? gmjobs_api() : nullptr; }
const gmjobs_table* current()
{
    const gmjobs_table* t = outside();
    return t ? t : gmjobs_local_api();
}

using Holder = std::shared_ptr<Task>;

gmjobs_step GMJOBS_CALL taskStep(gmjobs_ctx*, void* user)
{
    Task& t = **static_cast<Holder*>(user);
    t.run();
    t.state.store(1, std::memory_order_release);
    return GMJOBS_DONE;
}

void GMJOBS_CALL taskFinish(gmjobs_id, int, void* user)
{
    Holder* h = static_cast<Holder*>(user);
    int waiting = 0;
    (*h)->state.compare_exchange_strong(waiting, 2, std::memory_order_acq_rel);
    delete h;
}

struct Parallel
{
    int count = 0;
    const std::function<void(int)>* fn = nullptr;
    bool started = false;
};

void GMJOBS_CALL parallelPart(gmjobs_ctx*, std::uint32_t index, void* user)
{
    (*static_cast<Parallel*>(user)->fn)(static_cast<int>(index));
}

gmjobs_step GMJOBS_CALL parallelStep(gmjobs_ctx* ctx, void* user)
{
    Parallel* p = static_cast<Parallel*>(user);
    if (p->started)
        return GMJOBS_DONE;
    p->started = true;
    gmjobs_api()->parallel(ctx, static_cast<std::uint32_t>(p->count), parallelPart);
    return GMJOBS_PARALLEL;
}

} // namespace

void submitTask(const std::shared_ptr<Task>& task, bool urgent)
{
    const gmjobs_table* t = current();
    gmjobs_desc d = GMJOBS_DESC_INIT;
    d.name = "terrain";
    d.priority = urgent ? GMJOBS_HIGH : GMJOBS_NORMAL;
    d.step = taskStep;
    d.finish = taskFinish;
    d.user = new Holder(task);
    task->table = t;
    task->job = t->submit(&d);
    if (!task->job)
    {
        delete static_cast<Holder*>(d.user);
        task->run();
        task->state.store(1, std::memory_order_release);
        return;
    }
    if (gTasks.size() > 256)
    {
        std::vector<std::weak_ptr<Task>> live;
        for (auto& w : gTasks)
            if (auto s = w.lock(); s && !s->ended())
                live.push_back(w);
        gTasks.swap(live);
    }
    gTasks.push_back(task);
}

void waitTask(Task& task)
{
    if (!task.ended() && task.job)
        static_cast<const gmjobs_table*>(task.table)->wait(task.job, -1);
}

void cancelTask(Task& task)
{
    if (!task.ended() && task.job)
        static_cast<const gmjobs_table*>(task.table)->cancel(task.job);
}

void waitAllTasks()
{
    for (auto& w : gTasks)
        if (auto s = w.lock())
        {
            cancelTask(*s);
            waitTask(*s);
        }
    gTasks.clear();
}

void parallelFor(int count, const std::function<void(int)>& fn)
{
    const gmjobs_table* t = count > 1 ? outside() : nullptr;
    if (t && t->worker_count() > 0)
    {
        Parallel p;
        p.count = count;
        p.fn = &fn;
        gmjobs_desc d = GMJOBS_DESC_INIT;
        d.name = "terrain (parallel)";
        d.priority = GMJOBS_HIGH;
        d.step = parallelStep;
        d.user = &p;
        d.flags = GMJOBS_KEEP;
        const gmjobs_id job = t->submit(&d);
        if (job)
        {
            const int status = t->wait(job, -1);
            t->destroy(job);
            if (status == GMJOBS_STATUS_DONE)
                return;
        }
    }
    for (int i = 0; i < count; i++)
        fn(i);
}

void setThreads(bool allowed) { gAllowed = allowed; }

int threadCount()
{
    const gmjobs_table* t = outside();
    return t ? t->worker_count() : 0;
}

void pumpTasks(double budgetMs) { gmjobs_local_frame(budgetMs); }

} // namespace gmterrain
