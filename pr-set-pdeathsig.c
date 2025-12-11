#include <stdio.h>
#include <stdlib.h>
#include <sys/prctl.h>
#include <unistd.h>

int main(int argc, char const *argv[]) {
    if (argc < 3) {
        fprintf(stderr, "Usage: pr-set-pdeathsig SIGNUM COMMAND [ARG ...]\n");
        return 1;
    }
    int err = 1, signum = atoi(argv[1]);
    if (!signum) {
        fprintf(stderr, "Invalid signal number: %s\n", argv[1]);
        goto out;
    }
    if (err = prctl(PR_SET_PDEATHSIG, signum)) {
        fprintf(stderr, "Failed prctl call! err = %d\n", err);
        goto out;
    }
    if (err = execvp(argv[2], (char *const *)&argv[2])) {
        fprintf(stderr, "Failed execvp call! err = %d\n", err);
        goto out;
    }
out:
    return err;
}
