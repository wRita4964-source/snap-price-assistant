import json
from collections import Counter

with open("data/products.json", "r", encoding="utf-8") as f:
    data = json.load(f)

cats = Counter(p["category"] for p in data)
weird = [(cat, n) for cat, n in cats.items() if len(cat) > 15]

print(f"Total products: {len(data)}")
print(f"Total categories: {len(cats)}")
print(f"Categories with name > 15 chars: {len(weird)}")
print()
print("Main categories:")
for cat, n in sorted(cats.items(), key=lambda x: -x[1])[:30]:
    print(f"  {n:5d}  {cat}")

print()
print("Sample weird-category products:")
for p in data:
    if len(p["category"]) > 15:
        print(f"  name={p['name'][:40]}")
        print(f"  cat ={p['category'][:60]}")
        print(f"  spec={p['specs'][:60]}")
        print()
        break
