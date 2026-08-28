# Minitalk

A small Unix inter-process communication project written in **C** as part of the **42 curriculum**.

`Minitalk` implements communication between a client and a server using only Unix signals.

The client converts each character of a message into bits and transmits those bits using `SIGUSR1` and `SIGUSR2`. The server reconstructs the original message from the received signal sequence and prints it to standard output.

---

## Overview

The project consists of two programs:

* `server` — receives and reconstructs messages.
* `client` — sends messages to the server.

The server first prints its process ID:

```bash
./server
```

Example:

```text
PID: 42851
```

The client then uses that PID to send a message:

```bash
./client 42851 "Hello from Minitalk"
```

The server receives the message and prints:

```text
Hello from Minitalk
```

---

## How It Works

Unix signals are used to represent binary values.

For example:

```text
SIGUSR1 → 0
SIGUSR2 → 1
```

Each character is represented using 8 bits.

For example, the character:

```text
A
```

has the ASCII value:

```text
65
```

Binary representation:

```text
01000001
```

The client sends those bits one at a time:

```text
0 1 0 0 0 0 0 1
```

using signals.

The server receives the signals and reconstructs the original byte.

```text
Client
  |
  | SIGUSR1
  | SIGUSR2
  | SIGUSR1
  | ...
  v
Server
  |
  v
01000001
  |
  v
'A'
```

---

## Features

* Client/server architecture
* Unix signal communication
* `SIGUSR1` and `SIGUSR2`
* Bitwise message transmission
* ASCII character reconstruction
* Process ID handling
* Signal handlers
* Error handling
* Message transmission
* Memory-safe C implementation
* Docker support

---

## Technologies

* C
* Unix signals
* POSIX
* Bitwise operations
* Process management
* Make
* Docker
* Linux
* Git

---

## Build

Clone the repository:

```bash
git clone https://github.com/Mohahamdali/minitalk.git
cd minitalk
```

Compile:

```bash
make
```

This creates:

```text
server
client
```

---

## Usage

Start the server:

```bash
./server
```

The server displays its PID:

```text
PID: 42851
```

Open another terminal and run:

```bash
./client 42851 "Hello world"
```

The server should display:

```text
Hello world
```

---

## Communication Flow

The complete communication process looks like:

```text
./server
   |
   | prints PID
   v
42851
   |
   | client receives PID as argument
   v
./client 42851 "Hello"
   |
   | convert characters to bits
   v
01001000 01100101 01101100 ...
   |
   | SIGUSR1 / SIGUSR2
   v
server signal handler
   |
   | reconstruct bytes
   v
Hello
```

---

## Unix Signals

The project uses:

```c
SIGUSR1
SIGUSR2
```

These are user-defined Unix signals intended for application-specific communication.

Instead of sending a full character directly, the client sends its binary representation.

Conceptually:

```text
bit 0 → SIGUSR1
bit 1 → SIGUSR2
```

The server keeps track of the received bits until a full byte has been reconstructed.

---

## Bitwise Operations

Bitwise operations are an important part of Minitalk.

For example, to inspect a bit inside a character:

```c
(character >> bit_position) & 1
```

This allows the client to determine whether a specific bit is `0` or `1`.

On the server side, received bits can be combined to rebuild the original character.

---

## Process IDs

Unix processes are identified using a PID.

The server obtains its PID using:

```c
getpid();
```

The client receives that PID as a command-line argument.

Signals are then sent using:

```c
kill(pid, SIGUSR1);
```

or:

```c
kill(pid, SIGUSR2);
```

Despite its name, `kill()` is also used to send signals to running processes and does not necessarily terminate them.

---

## Makefile Commands

Compile the project:

```bash
make
```

Remove object files:

```bash
make clean
```

Remove object files and executables:

```bash
make fclean
```

Recompile everything:

```bash
make re
```

---

# Docker

The project can also be compiled and tested inside a Docker container.

Because Minitalk communicates using process IDs and Unix signals, the client and server are kept inside the same container during Docker testing.

## Dockerfile

```dockerfile
FROM debian:12

RUN apt-get update && \
    apt-get install -y \
        build-essential \
        make \
        procps \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY . .

RUN make

CMD ["./server"]
```

---

## Build the Docker Image

```bash
docker build -t minitalk .
```

---

## Start the Server

```bash
docker run -d --name minitalk minitalk
```

Because the server is the main container process, it normally runs as:

```text
PID 1
```

inside the container.

---

## Send a Message

Run the client inside the same container:

```bash
docker exec minitalk ./client 1 "Hello from Docker"
```

The client sends Unix signals to PID `1`, which is the Minitalk server.

Check the server output:

```bash
docker logs minitalk
```

---

## Stop the Container

```bash
docker rm -f minitalk
```

---

## `.dockerignore`

Recommended configuration:

```text
.git
*.o
server
client
```

This prevents unnecessary local files and Git metadata from being sent to the Docker build context.

---

## Why Client and Server Share a Container

Containers normally use separate PID namespaces.

For example:

```text
Container A
└── server → PID 1

Container B
└── client → PID 1
```

Even though both may see a process with PID `1`, those processes belong to different PID namespaces.

Because Minitalk communicates using Unix PIDs and signals rather than TCP ports, running the client through:

```bash
docker exec
```

keeps both processes in the same container and PID namespace.

---

## Testing

Start the server:

```bash
./server
```

Then test different messages:

```bash
./client <PID> "Hello"
```

```bash
./client <PID> "Minitalk 42"
```

```bash
./client <PID> "123456789"
```

You can also test longer messages to verify that the signal handling remains reliable.

---

## What I Learned

This project strengthened my understanding of:

* Unix processes
* Process IDs
* Unix signals
* Signal handlers
* `SIGUSR1` and `SIGUSR2`
* `kill()`
* `getpid()`
* Binary representation
* Bitwise operations
* Client/server communication
* Inter-process communication
* Asynchronous events
* Timing and synchronization
* Error handling in C
* Docker PID namespaces

---

## 42 Project

`Minitalk` is part of the **42 School curriculum**.

The project introduces low-level inter-process communication by requiring two independent programs to communicate using only Unix signals.

It provides a practical introduction to concepts used in operating systems, process management, asynchronous programming, and systems programming.

---

## Author

**Mohamed Hamdali**

GitHub: `Mohahamdali`

