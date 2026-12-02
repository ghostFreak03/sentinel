import random

total_true = 0

for session in range(100):
    true_count = 0
    trials = 300

    for _ in range(trials):
        if random.random() < 0.9:
            true_count += 1

    total_true += true_count
    percentage = (true_count / trials) * 100

    print(f"Session {session + 1}: {true_count}/{trials} | {percentage:.2f}%")