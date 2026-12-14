// Background work: on the threads of the GMJobs extension when the game has it, otherwise in slices on the game's thread (gmjobs_local.h).
#pragma once

#include <atomic>
#include <cstdint>
#include <functional>
#include <memory>

namespace gmterrain
{

// A piece of work that owns everything it touches. run() is called once, on any thread
struct Task
{
    virtual ~Task() = default;
    virtual void run() = 0;
    // true after run(), or when it was cancelled: the game's thread may then read the results
    bool ended() const { return state.load(std::memory_order_acquire) != 0; }
    bool ran() const { return state.load(std::memory_order_acquire) == 1; }
    std::atomic<int> state{0}; // 0 waiting or running, 1 ran, 2 cancelled
    std::uint64_t job = 0;
    const void* table = nullptr;
};

void submitTask(const std::shared_ptr<Task>& task, bool urgent); // if it can't be queued it runs at once
void waitTask(Task& task);
void cancelTask(Task& task);
void waitAllTasks(); // cancels what hasn't started: before the library goes away

// Calls fn(0..count-1) on as many threads as are free, and returns when all are done
void parallelFor(int count, const std::function<void(int)>& fn);

void setThreads(bool allowed); // false: never use GMJobs
int threadCount();             // 0 = no GMJobs, or no threads there
void pumpTasks(double budgetMs); // once a frame: works on the jobs that have no thread

} // namespace gmterrain
