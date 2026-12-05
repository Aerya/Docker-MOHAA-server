/* SPDX-License-Identifier: MIT
 * Reborn imports GLIBC_2.0 networking symbols whose compatibility implementation
 * uses i386 socketcall. Use modern direct syscalls under Docker's default
 * seccomp policy instead. No extra syscall permissions or capabilities needed.
 */
#define _GNU_SOURCE
#include <sys/socket.h>
#include <sys/syscall.h>
#include <unistd.h>

int socket(int domain, int type, int protocol) {
    return (int)syscall(SYS_socket, domain, type, protocol);
}
int bind(int fd, const struct sockaddr *addr, socklen_t len) {
    return (int)syscall(SYS_bind, fd, addr, len);
}
int connect(int fd, const struct sockaddr *addr, socklen_t len) {
    return (int)syscall(SYS_connect, fd, addr, len);
}
int getsockname(int fd, struct sockaddr *addr, socklen_t *len) {
    return (int)syscall(SYS_getsockname, fd, addr, len);
}
int getpeername(int fd, struct sockaddr *addr, socklen_t *len) {
    return (int)syscall(SYS_getpeername, fd, addr, len);
}
int getsockopt(int fd, int level, int opt, void *val, socklen_t *len) {
    return (int)syscall(SYS_getsockopt, fd, level, opt, val, len);
}
int setsockopt(int fd, int level, int opt, const void *val, socklen_t len) {
    return (int)syscall(SYS_setsockopt, fd, level, opt, val, len);
}
ssize_t sendto(int fd, const void *buf, size_t len, int flags,
               const struct sockaddr *addr, socklen_t addrlen) {
    return syscall(SYS_sendto, fd, buf, len, flags, addr, addrlen);
}
ssize_t recvfrom(int fd, void *buf, size_t len, int flags,
                 struct sockaddr *addr, socklen_t *addrlen) {
    return syscall(SYS_recvfrom, fd, buf, len, flags, addr, addrlen);
}
ssize_t send(int fd, const void *buf, size_t len, int flags) {
    return syscall(SYS_sendto, fd, buf, len, flags, 0, 0);
}
ssize_t recv(int fd, void *buf, size_t len, int flags) {
    return syscall(SYS_recvfrom, fd, buf, len, flags, 0, 0);
}
int shutdown(int fd, int how) {
    return (int)syscall(SYS_shutdown, fd, how);
}
