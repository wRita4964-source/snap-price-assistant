import json

with open("data/products.json", "r", encoding="utf-8") as f:
    data = json.load(f)

print(f"Total: {len(data)}")

from collections import Counter
cats = Counter(p["category"] for p in data)
for cat, n in cats.items():
    print(f"  {cat}: {n}")

neg = [p for p in data if p["price"] <= 0]
print(f"\nNegative/zero prices: {len(neg)}")

ids = [p["id"] for p in data]
dups = len(ids) - len(set(ids))
print(f"Duplicate IDs: {dups}")

print("\nSample price comparison (same product, 3 platforms):")
seen = set()
for p in data:
    name = p["name"]
    if name not in seen:
        rows = [x for x in data if x["name"] == name]
        if len(rows) == 3:
            seen.add(name)
            prices = {r["platform"]: r["price"] for r in rows}
            print(f"  {name}")
            for plat in ["京东", "天猫", "拼多多"]:
                print(f"    {plat}: ¥{prices.get(plat, 'N/A')}")
        if len(seen) >= 5:
            break
