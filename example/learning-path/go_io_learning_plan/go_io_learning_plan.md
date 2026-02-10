# Learning Plan: Go I/O Mastery

## Overview
**Goal**: To gain a comprehensive understanding of I/O operations in Go, from basic `io` package usage to advanced asynchronous I/O mechanisms like `epoll` and `io_uring`, and how Go handles them.
**Prerequisites**: Intermediate Go programming knowledge, basic understanding of I/O concepts.
**Total Time**: ~4-6 weeks (flexible, depending on depth of practice)

## Phase 1: Go `io` Package Fundamentals
### Goal
- [ ] Understand Go's core I/O interfaces, standard library implementations, and basic file operations.
### Duration
- [ ] 1 Week
### Topics
- [ ] `io.Reader`, `io.Writer`, `io.Closer`, `io.ReadWriter` interfaces
- [ ] `io.Copy`, `io.ReadAll` utilities
- [ ] `bytes.Buffer`, `bytes.Reader`, `strings.Reader`
- [ ] `bufio` package (`Reader`, `Writer`, `Scanner`) for buffered I/O
- [ ] `os` package for file I/O (`os.Open`, `os.Create`, `File` methods)
- [ ] Error handling for I/O operations (`io.EOF`)
### Resources
- [ ] [Go Tour: Concurrency - Readers and Writers](https://go.dev/tour/methods/20)
- [ ] [Go Doc: `io` package](https://pkg.go.dev/io)
- [ ] [Go Doc: `bytes` package](https://pkg.go.dev/bytes)
- [ ] [Go Doc: `bufio` package](https://pkg.go.dev/bufio)
- [ ] [Go Doc: `os` package (File operations)](https://pkg.go.dev/os#File)
### Practice
- [ ] Build a simple command-line tool that reads from `stdin`, processes the input (e.g., reverses lines, counts words), and writes to `stdout` or a specified file.
- [ ] Implement a function that copies content from one file to another using `io.Copy`.
### Code Example
```go
package main

import (
	"fmt"
	"io"
	"os"
	"strings"
)

func main() {
	// Example 1: Reading from a string and writing to stdout
	r := strings.NewReader("Hello, Go I/O!\n")
	_, err := io.Copy(os.Stdout, r)
	if err != nil {
		fmt.Println("Error copying:", err)
	}

	// Example 2: Buffered reading from a file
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

	bufReader := io.LimitReader(file, 10) // Read only first 10 bytes
	data, err := io.ReadAll(bufReader)
	if err != nil {
		fmt.Println("Error reading from buffered reader:", err)
		return
	}
	fmt.Printf("Read from file (limited): %s\n", data)
}
```

## Phase 2: Network I/O and Non-Blocking Patterns in Go
### Goal
- [ ] Work with `net` package for TCP/UDP, implementing concurrent servers, and understanding Go's approach to non-blocking I/O using goroutines and channels.
### Duration
- [ ] 1.5 Weeks
### Topics
- [ ] `net.Listener`, `net.Conn`, `net.Dial`
- [ ] TCP servers and clients
- [ ] UDP servers and clients
- [ ] HTTP servers (`net/http` package basics)
- [ ] Concurrency for I/O: Goroutines per connection, `sync.WaitGroup`
- [ ] Graceful shutdown with `context` and `select`
- [ ] Timeouts and deadlines on network connections
- [ ] Understanding how Go runtime handles blocking system calls (M-N scheduling)
### Resources
- [ ] [Go Doc: `net` package](https://pkg.go.dev/net)
- [ ] [Go Doc: `net/http` package](https://pkg.go.dev/net/http)
- [ ] [Go Doc: `context` package](https://pkg.go.dev/context)
- [ ] [A TCP Server in Go](https://qvault.io/golang/go-tcp-server/)
- [ ] [Writing a TCP client and server in Go](https://medium.com/@matryer/writing-a-tcp-client-and-server-in-go-24c30c1f6a27)
### Practice
- [ ] Build a simple TCP echo server that handles multiple concurrent clients.
- [ ] Create a client that connects to the echo server, sends messages, and receives responses.
- [ ] Implement graceful shutdown for the TCP server using `context`.
### Code Example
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

	// Set a read deadline
	conn.SetReadDeadline(time.Now().Add(10 * time.Second))

	if _, err := io.Copy(conn, conn); err != nil { // Echo back whatever is received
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
		go handleConnection(conn) // Handle each connection in a new goroutine
	}
}
```

## Phase 3: Low-Level I/O and OS Interactions (select/poll/epoll)
### Goal
- [ ] Understand the underlying OS mechanisms for multiplexing I/O and how Go's runtime leverages them.
### Duration
- [ ] 1 Week
### Topics
- [ ] Blocking vs. Non-blocking I/O at the OS level
- [ ] The C10K problem and I/O multiplexing
- [ ] `select` and `poll` system calls: concepts, limitations
- [ ] `epoll` (Linux), `kqueue` (FreeBSD/macOS): edge-triggered vs. level-triggered, event models
- [ ] How Go's network poller integrates with these system calls
- [ ] Brief introduction to `syscall` package for very low-level operations (cautionary note: rarely needed in typical Go applications)
### Resources
- [ ] [The Go netpoller](https://blog.cloudflare.com/go-netpoller/)
- [ ] [Linux `epoll` man page](https://man7.org/linux/man-pages/man7/epoll.7.html) (Conceptual understanding)
- [ ] [Beej's Guide to Network Programming (Section on `select()`/`poll()`)](https://beej.us/guide/bgnet/html/#select) (Conceptual understanding from C perspective)
- [ ] [Go Doc: `runtime` package (relevant to scheduler and netpoller)](https://pkg.go.dev/runtime)
### Practice
- [ ] Research how Go's `net` package specifically utilizes `epoll` (on Linux) or `kqueue` (on macOS/FreeBSD) in its internal network poller.
- [ ] (Advanced/Optional) Explore the `golang.org/x/sys/unix` package to see if you can manually create a simplified `epoll` or `kqueue` instance, but understand this is usually not done in production Go code.
### Code Example
```go
// Conceptual understanding:
// In Go, when you call conn.Read() or conn.Write() on a net.Conn,
// if the operation would block, the Go runtime's network poller
// (which uses epoll/kqueue internally) handles it.
//
// 1. The goroutine attempting the I/O operation is parked.
// 2. The underlying file descriptor is registered with epoll/kqueue for readability/writability events.
// 3. Other goroutines continue to run on available OS threads.
// 4. When an I/O event occurs (e.g., data arrives on the socket),
//    the OS notifies the Go runtime's poller.
// 5. The poller unparks the waiting goroutine and schedules it to run,
//    allowing the I/O operation to complete without the application thread
//    ever truly blocking.
//
// This is why Go's model of "goroutine per connection" is efficient
// and allows for high concurrency with blocking I/O calls.
```

## Phase 4: `io_uring` and Advanced Asynchronous I/O
### Goal
- [ ] Understand `io_uring` as a modern, high-performance asynchronous I/O interface for Linux and explore its current integration/use in Go.
### Duration
- [ ] 1.5 Weeks
### Topics
- [ ] Limitations of traditional `select`/`poll`/`epoll` (still involve system calls per event)
- [ ] `io_uring` concepts: Submission Queue (SQ), Completion Queue (CQ), ring buffers
- [ ] Zero-copy I/O with `io_uring`
- [ ] Asynchronous file I/O, network I/O, and even system calls
- [ ] Why `io_uring` is a game-changer for high-performance applications
- [ ] Current state of `io_uring` support and libraries in Go
- [ ] Potential future implications for Go's network poller or specialized libraries
### Resources
- [ ] [`io_uring` documentation (kernel.org)](https://docs.kernel.org/core-api/io_uring.html)
- [ ] [What is io_uring?](https://lwn.net/Articles/767075/) (LWN.net article)
- [ ] [A tour of io_uring](https://unixism.net/2020/04/io_uring-by-example-a-tour-of-io_uring/)
- [ ] [Go issue for `io_uring` integration](https://github.com/golang/go/issues/42431) (to understand discussion and progress)
- [ ] [Third-party Go `io_uring` libraries (e.g., `go-uring`)](https://github.com/hodgesds/go-io_uring) (Explore and understand usage, but be aware of maturity)
### Practice
- [ ] Read through the `io_uring` documentation and articles to grasp its core concepts (SQ/CQ, submission commands, completion events).
- [ ] Explore existing Go libraries (e.g., `go-uring`) that wrap `io_uring`. Try to implement a very basic file read or write operation using one of these libraries (Linux environment required).
- [ ] Analyze benchmarks or discussions comparing `io_uring` performance with traditional `epoll`-based I/O.
### Code Example
```go
package main

import (
	"fmt"
)

func main() {
	fmt.Println("io_uring is a Linux-specific advanced asynchronous I/O interface.")
	fmt.Println("Go's standard library currently abstracts away epoll/kqueue for network I/O.")
	fmt.Println("Direct io_uring usage in Go typically requires third-party libraries and 'unsafe' operations.")

	// --- Conceptual usage with a hypothetical `go-uring` library ---
	// This code will NOT compile or run without a proper go-uring library and Linux environment.
	// It's meant to illustrate the pattern of using submission and completion queues.

	/*
		// Example pseudo-code (requires a go-uring library and Linux OS):
		// import "github.com/some-user/go-uring" // Replace with actual library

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
	fmt.Println("\nTo actually use io_uring, you'd need a third-party library and a Linux system.")
}
```

## Capstone Project
### Title
- [ ] High-Performance Concurrent Key-Value Store with Custom Networking
### Brief
- [ ] Build a simple in-memory key-value store that exposes a custom TCP protocol. The server should handle thousands of concurrent client connections efficiently.
- [ ] **Phase 1 Integration**: Use `bufio` for efficient reading/writing of protocol messages, and `io.Reader`/`io.Writer` interfaces for data transfer.
- [ ] **Phase 2 Integration**: Implement the server using `net.Listener` and `net.Conn`, handling each client connection with a goroutine. Incorporate graceful shutdown and connection timeouts. Design a simple text-based protocol (e.g., `GET <key>`, `SET <key> <value>`)
- [ ] **Phase 3/4 Application**: While you won't directly implement `epoll` or `io_uring`, the goal is to understand how Go's standard `net` package, leveraging these OS features, enables your server to achieve high concurrency without explicit `select`/`poll`/`epoll` calls in your application code. For an advanced challenge, if on Linux, explore how a `go-uring` library could potentially optimize file persistence for the key-value store (e.g., logging operations to disk asynchronously).
