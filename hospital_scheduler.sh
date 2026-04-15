#!/bin/bash

python3 <<EOF

print("===== HOSPITAL CPU SCHEDULER =====")

class Patient:
    def __init__(self, pid, arrival, burst, priority):
        self.pid = pid
        self.arrival = arrival
        self.burst = burst
        self.priority = priority
        self.waiting = 0
        self.turnaround = 0

# INPUT
n = int(input("Enter number of patients: "))
patients = []

for i in range(n):
    print(f"Enter arrival, burst, priority for Patient {i+1}:")
    a, b, p = map(int, input().split())
    patients.append(Patient(i+1, a, b, p))

print("\\nChoose Scheduling Algorithm:")
print("1. FCFS")
print("2. Priority Scheduling")
print("3. Round Robin")

choice = int(input("Enter choice: "))

time = 0
gantt = []

# ---------------- FCFS ----------------
if choice == 1:
    patients.sort(key=lambda x: x.arrival)

    for p in patients:
        if time < p.arrival:
            time = p.arrival
        p.waiting = time - p.arrival
        time += p.burst
        p.turnaround = p.waiting + p.burst
        gantt.append((p.pid, time))

# ---------------- PRIORITY ----------------
elif choice == 2:
    remaining = patients[:]

    while remaining:
        ready = [p for p in remaining if p.arrival <= time]

        if not ready:
            time += 1
            continue

        p = min(ready, key=lambda x: x.priority)

        p.waiting = time - p.arrival
        time += p.burst
        p.turnaround = p.waiting + p.burst

        gantt.append((p.pid, time))
        remaining.remove(p)

# ---------------- ROUND ROBIN ----------------
elif choice == 3:
    tq = int(input("Enter Time Quantum: "))
    queue = patients[:]
    rem_bt = {p.pid: p.burst for p in patients}

    while queue:
        p = queue.pop(0)

        if rem_bt[p.pid] > tq:
            time += tq
            rem_bt[p.pid] -= tq
            gantt.append((p.pid, time))
            queue.append(p)
        else:
            time += rem_bt[p.pid]
            p.waiting = time - p.arrival - p.burst
            p.turnaround = p.waiting + p.burst
            gantt.append((p.pid, time))
            rem_bt[p.pid] = 0

# ---------------- OUTPUT ----------------

print("\\n===== GANTT CHART =====")
print("0", end=" ")
for pid, t in gantt:
    print(f"| P{pid} | {t}", end=" ")
print()

print("\\n===== RESULTS =====")
total_wt = total_tat = 0

for p in patients:
    print(f"P{p.pid}: Waiting Time = {p.waiting}, Turnaround Time = {p.turnaround}")
    total_wt += p.waiting
    total_tat += p.turnaround

print(f"\\nAverage Waiting Time: {total_wt/n:.2f}")
print(f"Average Turnaround Time: {total_tat/n:.2f}")

EOF
