.pragma library

// How far several downloads and copies are together, in percent, or -1 if nobody knows.
//
// jobs are those that still run, { percentage, total, processed }, with -1 for an unknown
// percentage and 0 for unknown bytes. done are the sizes of those that have finished meanwhile.
// They still count, or the progress would jump back each time that one is done.
function overall(jobs, done) {
    if (jobs.length === 0)
        return -1;

    if (jobs.every((job) => job.total > 0) && done.every((total) => total > 0)) {
        const before = done.reduce((sum, total) => sum + total, 0);
        const total = jobs.reduce((sum, job) => sum + job.total, before);
        const processed = jobs.reduce((sum, job) => sum + Math.min(job.total, job.processed), before);
        return Math.floor(100 * processed / total);
    }
    // Without the sizes, each counts the same.
    const known = jobs.filter((job) => job.percentage >= 0);
    if (known.length === 0)
        return -1;

    const sum = known.reduce((all, job) => all + job.percentage, 100 * done.length);
    return Math.floor(sum / (known.length + done.length));
}
