"""Train a tiny neural network to tell handwritten digits apart, on a GPU if there is one."""
import time

import torch
from sklearn.datasets import load_digits
from sklearn.model_selection import train_test_split

device = "cuda" if torch.cuda.is_available() else "cpu"
print(f"PyTorch {torch.__version__}, built for CUDA {torch.version.cuda}, running on: {device}")

# A tensor is a table of numbers with any number of dimensions. AI is mostly this line, very often:
a = torch.rand(2000, 2000, device=device)
start = time.time()
b = a @ a
print(f"2000x2000 matrix multiplication: {(time.time() - start) * 1000:.0f} ms, result {tuple(b.shape)}")

# 1797 pictures of digits, 8x8 pixels, with the right answer
x, y = load_digits(return_X_y=True)
x_train, x_test, y_train, y_test = train_test_split(x / 16, y, test_size=0.2, random_state=0)
to = lambda data, kind: torch.tensor(data, dtype=kind, device=device)
x_train, x_test = to(x_train, torch.float32), to(x_test, torch.float32)
y_train, y_test = to(y_train, torch.long), to(y_test, torch.long)

torch.manual_seed(0)
model = torch.nn.Sequential(torch.nn.Linear(64, 32), torch.nn.ReLU(), torch.nn.Linear(32, 10)).to(device)
print(f"parameters: {sum(p.numel() for p in model.parameters())}   (a 2B language model has 2,000,000,000)")
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)


def accuracy():
    with torch.no_grad():
        return (model(x_test).argmax(1) == y_test).float().mean().item()


print(f"before training: {accuracy():.0%} right")
for step in range(1, 201):
    loss = torch.nn.functional.cross_entropy(model(x_train), y_train)   # how wrong is it?
    optimizer.zero_grad()
    loss.backward()                                                     # which way is less wrong?
    optimizer.step()                                                    # one small step that way
    if step % 50 == 0:
        print(f"step {step}: loss {loss.item():.3f}, {accuracy():.0%} right on pictures it hasn't seen")

torch.save(model.state_dict(), "digits.pt")
