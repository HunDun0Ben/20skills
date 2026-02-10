# Go I/O 学习计划

## 概述
**目标**：全面理解 Go 语言中的 I/O 操作，从基本的 `io` 包使用到像 `epoll` 和 `io_uring` 这样高级的异步 I/O 机制，以及 Go 如何处理它们。
**先决条件**：Go 语言中级编程知识，对 I/O 概念有基本理解。
**总时长**：约 4-6 周（灵活，取决于实践深度）

## 阶段 1: Go `io` 包基础
### 目标
- [ ] 理解 Go 语言核心的 I/O 接口、标准库实现和基本文件操作。
### 时长
- [ ] 1 周
### 主题
- [ ] `io.Reader`, `io.Writer`, `io.Closer`, `io.ReadWriter` 接口
- [ ] `io.Copy`, `io.ReadAll` 工具函数
- [ ] `bytes.Buffer`, `bytes.Reader`, `strings.Reader`
- [ ] `bufio` 包 (`Reader`, `Writer`, `Scanner`) 用于缓冲 I/O
- [ ] `os` 包用于文件 I/O (`os.Open`, `os.Create`, `File` 方法)
- [ ] I/O 操作的错误处理 (`io.EOF`)
### 资源
- [ ] [Go Tour: Concurrency - Readers and Writers (Go 并发教程 - 阅读器和写入器)](https://go.dev/tour/methods/20)
- [ ] [Go Doc: `io` package (Go 文档：`io` 包)](https://pkg.go.dev/io)
- [ ] [Go Doc: `bytes` package (Go 文档：`bytes` 包)](https://pkg.go.dev/bytes)
- [ ] [Go Doc: `bufio` package (Go 文档：`bufio` 包)](https://pkg.go.dev/bufio)
- [ ] [Go Doc: `os` package (File operations) (Go 文档：`os` 包 - 文件操作)](https://pkg.go.dev/os#File)
### 实践
- [ ] 构建一个简单的命令行工具，从 `stdin` 读取输入，处理输入（例如，反转行，统计单词），然后写入 `stdout` 或指定文件。
- [ ] 实现一个使用 `io.Copy` 将一个文件内容复制到另一个文件的函数。
### 代码示例
```go
package main

import (
	"fmt"
	"io"
	"os"
	"strings"
)

func main() {
	// 示例 1: 从字符串读取并写入 stdout
	r := strings.NewReader("Hello, Go I/O!\n")
	_, err := io.Copy(os.Stdout, r)
	if err != nil {
		fmt.Println("Error copying:", err)
	}

	// 示例 2: 从文件进行缓冲读取
	content := []byte("This is some file content.\n")
	err = os.WriteFile("test.txt", content, 0644)
	if err != nil {
		fmt.Println("Error writing file:", err)
		return
	}
	defer os.Remove("test.txt")

	file, err := os.Open("test.txt")
	if err != nil {
		fmt.Println("Error opening file:", err)
		return
	}
	defer file.Close()

	bufReader := io.LimitReader(file, 10) // 只读取前 10 个字节
	data, err := io.ReadAll(bufReader)
	if err != nil {
		fmt.Println("Error reading from buffered reader:", err)
		return
	}
	fmt.Printf("Read from file (limited): %s\n", data)
}
```

## 阶段 2: 网络 I/O 和 Go 中的非阻塞模式
### 目标
- [ ] 使用 `net` 包进行 TCP/UDP 操作，实现并发服务器，并理解 Go 使用 goroutine 和 channel 实现非阻塞 I/O 的方法。
### 时长
- [ ] 1.5 周
### 主题
- [ ] `net.Listener`, `net.Conn`, `net.Dial`
- [ ] TCP 服务器和客户端
- [ ] UDP 服务器和客户端
- [ ] HTTP 服务器 (`net/http` 包基础)
- [ ] I/O 并发：每个连接使用 Goroutine，`sync.WaitGroup`
- [ ] 使用 `context` 和 `select` 优雅关机
- [ ] 网络连接的超时和截止时间
- [ ] 理解 Go 运行时如何处理阻塞系统调用（M-N 调度）
### 资源
- [ ] [Go Doc: `net` package (Go 文档：`net` 包)](https://pkg.go.dev/net)
- [ ] [Go Doc: `net/http` package (Go 文档：`net/http` 包)](https://pkg.go.dev/net/http)
- [ ] [Go Doc: `context` package (Go 文档：`context` 包)](https://pkg.go.dev/context)
- [ ] [A TCP Server in Go (Go 中的 TCP 服务器)](https://qvault.io/golang/go-tcp-server/)
- [ ] [Writing a TCP client and server in Go (在 Go 中编写 TCP 客户端和服务器)](https://medium.com/@matryer/writing-a-tcp-client-and-server-in-go-24c30c1f6a27)
### 实践
- [ ] 构建一个简单的 TCP 回显服务器，处理多个并发客户端。
- [ ] 创建一个客户端，连接到回显服务器，发送消息并接收响应。
- [ ] 使用 `context` 为 TCP 服务器实现优雅关机。
### 代码示例
```go
package main

import (
	"fmt"
	"io"
	"log"
	"net"
	"time"
)

func handleConnection(conn net.Conn) {
	defer conn.Close()
	log.Printf("Serving %s\n", conn.RemoteAddr().String())

	// 设置读取截止时间
	conn.SetReadDeadline(time.Now().Add(10 * time.Second))

	if _, err := io.Copy(conn, conn); err != nil { // 将收到的内容原样返回
		log.Printf("Error during copy: %v\n", err)
	}
	log.Printf("Closed connection for %s\n", conn.RemoteAddr().String())
}

func main() {
	listener, err := net.Listen("tcp", ":8080")
	if err != nil {
		log.Fatalf("Error listening: %v", err)
	}
	defer listener.Close()

	log.Println("Listening on :8080")
	for {
		conn, err := listener.Accept()
		if err != nil {
			log.Printf("Error accepting connection: %v\n", err)
			continue
		}
		go handleConnection(conn) // 在新的 goroutine 中处理每个连接
	}
}
```

## 阶段 3: 低级别 I/O 和操作系统交互 (select/poll/epoll)
### 目标
- [ ] 理解 I/O 多路复用的底层操作系统机制，以及 Go 运行时如何利用它们。
### 时长
- [ ] 1 周
### 主题
- [ ] 操作系统层面的阻塞与非阻塞 I/O
- [ ] C10K 问题和 I/O 多路复用
- [ ] `select` 和 `poll` 系统调用：概念、限制
- [ ] `epoll` (Linux), `kqueue` (FreeBSD/macOS)：边缘触发与水平触发，事件模型
- [ ] Go 的网络轮询器如何与这些系统调用集成
- [ ] 简要介绍 `syscall` 包进行非常低级别的操作（注意：在典型的 Go 应用程序中很少需要）
### 资源
- [ ] [The Go netpoller (Go 网络轮询器)](https://blog.cloudflare.com/go-netpoller/)
- [ ] [Linux `epoll` man page (Linux `epoll` 手册页)](https://man7.org/linux/man-pages/man7/epoll.7.html) (概念理解)
- [ ] [Beej's Guide to Network Programming (Section on `select()`/`poll()`) (Beej 的网络编程指南 - `select()`/`poll()` 部分)](https://beej.us/guide/bgnet/html/#select) (从 C 语言角度理解概念)
- [ ] [Go Doc: `runtime` package (Go 文档：`runtime` 包 - 与调度器和网络轮询器相关)](https://pkg.go.dev/runtime)
### 实践
- [ ] 研究 Go 的 `net` 包如何在其内部网络轮询器中具体使用 `epoll` (在 Linux 上) 或 `kqueue` (在 macOS/FreeBSD 上)。
- [ ] (高级/可选) 探索 `golang.org/x/sys/unix` 包，看看是否可以手动创建一个简化的 `epoll` 或 `kqueue` 实例，但要理解这在生产 Go 代码中通常不这样做。
### 代码示例
```go
// 概念理解:
// 在 Go 中，当你对 net.Conn 调用 conn.Read() 或 conn.Write() 时，
// 如果操作会阻塞，Go 运行时的网络轮询器（内部使用 epoll/kqueue）会处理它。
//
// 1. 尝试进行 I/O 操作的 goroutine 被挂起。
// 2. 底层文件描述符在 epoll/kqueue 中注册可读/可写事件。
// 3. 其他 goroutine 继续在可用的操作系统线程上运行。
// 4. 当 I/O 事件发生时（例如，数据到达套接字），
//    操作系统通知 Go 运行时的轮询器。
// 5. 轮询器唤醒等待的 goroutine 并安排其运行，
//    从而允许 I/O 操作完成，而应用程序线程从未真正阻塞。
//
// 这就是为什么 Go 的“每个连接一个 goroutine”模型是高效的，
// 并且可以通过阻塞 I/O 调用实现高并发。
```

## 阶段 4: `io_uring` 和高级异步 I/O
### 目标
- [ ] 理解 `io_uring` 作为 Linux 现代、高性能异步 I/O 接口，并探索其在 Go 中的当前集成/使用情况。
### 时长
- [ ] 1.5 周
### 主题
- [ ] 传统 `select`/`poll`/`epoll` 的局限性（仍然涉及每个事件的系统调用）
- [ ] `io_uring` 概念：提交队列 (SQ), 完成队列 (CQ), 环形缓冲区
- [ ] `io_uring` 的零拷贝 I/O
- [ ] 异步文件 I/O、网络 I/O，甚至系统调用
- [ ] 为什么 `io_uring` 是高性能应用程序的颠覆者
- [ ] `io_uring` 在 Go 中的支持和库的现状
- [ ] 对 Go 网络轮询器或专用库的潜在未来影响
### 资源
- [ ] [`io_uring` documentation (kernel.org) (`io_uring` 文档)](https://docs.kernel.org/core-api/io_uring.html)
- [ ] [What is io_uring? (什么是 io_uring?)](https://lwn.net/Articles/767075/) (LWN.net 文章)
- [ ] [A tour of io_uring (io_uring 之旅)](https://unixism.net/2020/04/io_uring-by-example-a-tour-of-io_uring/)
- [ ] [Go issue for `io_uring` integration (Go 对 `io_uring` 集成的议题)](https://github.com/golang/go/issues/42431) (理解讨论和进展)
- [ ] [Third-party Go `io_uring` libraries (e.g., `go-uring`) (第三方 Go `io_uring` 库，例如 `go-uring`)](https://github.com/hodgesds/go-io_uring) (探索和理解使用，但要注意其成熟度)
### 实践
- [ ] 阅读 `io_uring` 文档和文章，掌握其核心概念（SQ/CQ、提交命令、完成事件）。
- [ ] 探索现有的 Go 库（例如 `go-uring`）封装 `io_uring`。尝试使用这些库之一实现一个非常基本的文件读写操作（需要 Linux 环境）。
- [ ] 分析比较 `io_uring` 性能与传统基于 `epoll` 的 I/O 的基准测试或讨论。
### 代码示例
```go
package main

import (
	"fmt"
)

func main() {
	fmt.Println("io_uring 是 Linux 特有的高级异步 I/O 接口。")
	fmt.Println("Go 的标准库目前通过抽象处理 epoll/kqueue 进行网络 I/O。")
	fmt.Println("在 Go 中直接使用 io_uring 通常需要第三方库和 'unsafe' 操作。")

	// --- 使用假设的 `go-uring` 库的概念性用法 ---
	// 在没有合适的 go-uring 库和 Linux 环境下，此代码不会编译或运行。
	// 它旨在说明使用提交和完成队列的模式。

	/*
		// 示例伪代码 (需要 go-uring 库和 Linux 操作系统):
		// import "github.com/some-user/go-uring" // 替换为实际库

		// ring, err := uring.Setup(1024, nil)
		// if err != nil {
		// 	log.Fatalf("Failed to setup io_uring: %v", err)
		// }
		// defer ring.Close()

		// file, err := os.OpenFile("test_uring.txt", os.O_CREATE|os.O_RDWR, 0644)
		// if err != nil {
		// 	log.Fatalf("Failed to open file: %v", err)
		// }
		// defer os.Remove("test_uring.txt")
		// defer file.Close()

		// data := []byte("Hello from io_uring!")
		// buffer := make([]byte, len(data))
		// copy(buffer, data)

		// sqe := ring.GetSQE()
		// if sqe == nil {
		// 	log.Fatal("No SQE available")
		// }
		// sqe.PrepareWrite(file.Fd(), uintptr(unsafe.Pointer(&buffer[0])), uint32(len(buffer)), 0)
		// sqe.UserData = 1

		// _, err = ring.SubmitAndWait(1)
		// if err != nil {
		// 	log.Fatalf("Failed to submit or wait: %v", err)
		// }

		// cqe, err := ring.PeekCQE()
		// if err != nil {
		// 	log.Fatalf("Failed to peek CQE: %v", err)
		// }
		// defer ring.SeenCQE(cqe)

		// if cqe.UserData == 1 && cqe.Res >= 0 {
		// 	fmt.Printf("Successfully wrote %d bytes to file via io_uring.\n", cqe.Res)
		// } else {
		// 	fmt.Printf("io_uring write failed: res=%d, flags=%d\n", cqe.Res, cqe.Flags)
		// }
	*/
	fmt.Println("\n要在 Go 中实际使用 io_uring，你需要一个第三方库和一个 Linux 系统。")
}
```

## 毕业项目
### 标题
- [ ] 具备自定义网络功能的高性能并发键值存储
### 简述
- [ ] 构建一个简单的内存键值存储，通过自定义 TCP 协议提供服务。服务器应能高效处理数千个并发客户端连接。
- [ ] **阶段 1 集成**：使用 `bufio` 进行高效的协议消息读写，并使用 `io.Reader`/`io.Writer` 接口进行数据传输。
- [ ] **阶段 2 集成**：使用 `net.Listener` 和 `net.Conn` 实现服务器，每个客户端连接由一个 goroutine 处理。实现优雅关机和连接超时。设计一个简单的基于文本的协议（例如，`GET <key>`，`SET <key> <value>`)。
- [ ] **阶段 3/4 应用**：虽然你不会直接实现 `epoll` 或 `io_uring`，但目标是理解 Go 的标准 `net` 包如何利用这些操作系统特性，使你的服务器在不显式调用 `select`/`poll`/`epoll` 的情况下实现高并发。对于高级挑战，如果是在 Linux 上，可以探索 `go-uring` 库如何优化键值存储的文件持久化（例如，异步记录操作到磁盘）。
