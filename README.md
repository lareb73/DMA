# DMA + FIFO Buffer Controller

## 📌 Project Overview

This project implements a **Direct Memory Access (DMA) controller with a FIFO buffer** using RTL design. The DMA controller manages data transfers between **memory-mapped peripherals and system memory** with minimal CPU intervention.

The DMA controller is implemented as a **Finite State Machine (FSM)** that controls the complete transfer sequence, while the FIFO buffer provides temporary storage for data during the transfer and helps manage differences between the source and destination data flow.

## 🎯 Objective

The main objective of this project is to complete and verify the implementation of a **DMA FSM controller** by implementing the required state logic and integrating a FIFO buffer for reliable data buffering.

The DMA controller performs the following operations:

* Waits for a transfer request and configuration.
* Reads data from the source.
* Stores/transfers data through the FIFO buffer.
* Writes data to the destination.
* Updates source and destination addresses.
* Manages transfer counts and burst transfers.
* Signals completion when the requested transfer is finished.

## 🧠 DMA FSM States

The DMA controller consists of five main states:

### 1. IDLE

The controller remains in the `IDLE` state while waiting for a valid DMA transfer request and configuration.

**Responsibilities:**

* Wait for `start`/transfer request.
* Initialize transfer parameters.
* Prepare source and destination addresses.
* Move to `READ` when a transfer begins.

### 2. READ

The `READ` state initiates and controls the read operation from the source memory or peripheral.

**Responsibilities:**

* Generate/read source address.
* Request source data.
* Capture valid incoming data.
* Push received data into the FIFO buffer.
* Move toward `WRITE` when data is available.

### 3. WRITE

The `WRITE` state transfers data from the FIFO to the destination.

**Responsibilities:**

* Check FIFO data availability.
* Read/pop data from the FIFO.
* Write data to the destination address.
* Generate the required write control signals.
* Proceed to `INCREMENT` after a successful write.

### 4. INCREMENT

The `INCREMENT` state updates the DMA transfer information.

**Responsibilities:**

* Increment source address.
* Increment destination address.
* Decrement remaining transfer count.
* Manage burst transfers.
* Determine whether more data needs to be transferred.

If data remains, the FSM returns to `READ`. If the complete transfer has finished, it moves to `DONE`.

### 5. DONE

The `DONE` state indicates that the DMA transfer has been successfully completed.

**Responsibilities:**

* Assert the transfer-complete signal.
* Clear/reset required control information.
* Prepare the DMA controller for the next request.
* Return to `IDLE`.

## 🔄 DMA Transfer Flow

```text
             ┌──────────┐
             │   IDLE   │
             └────┬─────┘
                  │ Start
                  ▼
             ┌──────────┐
             │   READ   │
             └────┬─────┘
                  │ Data
                  ▼
             ┌──────────┐
             │   FIFO   │
             │  BUFFER  │
             └────┬─────┘
                  │ Data Available
                  ▼
             ┌──────────┐
             │  WRITE   │
             └────┬─────┘
                  │
                  ▼
             ┌──────────┐
             │INCREMENT │
             └────┬─────┘
                  │
             ┌────┴─────┐
             │          │
        More Data    Transfer Done
             │          │
             ▼          ▼
          READ        DONE
                        │
                        ▼
                      IDLE
```

## 📦 FIFO Buffer

The FIFO acts as an intermediate buffer between the DMA read and write operations.

### FIFO Operations

**Write into FIFO:**

```text
Source → DMA READ → FIFO
```

**Read from FIFO:**

```text
FIFO → DMA WRITE → Destination
```

The FIFO helps decouple the read and write sides of the DMA controller and prevents data loss when the source and destination cannot operate at exactly the same rate.

Typical FIFO signals include:

* `wr_en` — FIFO write enable
* `rd_en` — FIFO read enable
* `din` — Input data
* `dout` — Output data
* `full` — FIFO full indication
* `empty` — FIFO empty indication
* `wr_ptr` — Write pointer
* `rd_ptr` — Read pointer

## ⚙️ DMA Control Signals

Typical DMA control and status signals include:

| Signal           | Description                             |
| ---------------- | --------------------------------------- |
| `start`          | Starts a DMA transfer                   |
| `src_addr`       | Source memory/peripheral address        |
| `dst_addr`       | Destination memory address              |
| `transfer_count` | Number of data units to transfer        |
| `read_en`        | Enables read operation                  |
| `write_en`       | Enables write operation                 |
| `fifo_wr_en`     | Writes data into FIFO                   |
| `fifo_rd_en`     | Reads data from FIFO                    |
| `done`           | Indicates transfer completion           |
| `busy`           | Indicates DMA is currently transferring |

## 🔧 Implementation Tasks

### Task 1 — FSM State Implementation

Complete the missing FSM logic for:

* `IDLE`
* `READ`
* `WRITE`
* `INCREMENT`
* `DONE`

### Task 2 — FIFO Integration

Integrate the FIFO buffer between the DMA read and write paths.

### Task 3 — Address Management

Implement source and destination address updates after each successful transfer.

### Task 4 — Transfer Count

Maintain the number of remaining transfers and detect the end of the DMA operation.

### Task 5 — Completion

Generate the `DONE`/completion indication after the complete transfer has finished.

## 🛠️ Technologies

* **Verilog/SystemVerilog**
* **RTL Design**
* **Finite State Machine (FSM)**
* **DMA Controller**
* **FIFO Buffer**
* **Digital Design**
* **Simulation & Verification**

## 📁 Suggested Project Structure

```text
DMA-FIFO/
│
├── rtl/
│   ├── dma_controller.v
│   └── fifo.v
│
├── tb/
│   └── dma_fifo_tb.v
│
├── simulation/
│   └── waveforms/
│
├── README.md
└── screenshots/
```

## 🚀 Expected Result

After implementation and simulation, the DMA controller should be able to:

1. Receive a transfer request.
2. Read data from the source.
3. Store the data in the FIFO.
4. Write FIFO data to the destination.
5. Increment addresses after each transfer.
6. Track the remaining transfer count.
7. Detect completion.
8. Assert the `DONE` signal.
9. Return to the `IDLE` state for the next transfer.

## 📚 Key Concepts Demonstrated

This project demonstrates practical understanding of:

* DMA architecture
* FSM-based controller design
* FIFO buffering
* Memory-to-memory data transfer
* Peripheral-to-memory transfer concepts
* Address generation
* Transfer-count management
* RTL coding
* Sequential and combinational logic
* Hardware control-flow design
* Simulation and waveform-based debugging
