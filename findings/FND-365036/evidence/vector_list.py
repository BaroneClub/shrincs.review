# For each defined key type: which wrong key_data lengths a passing-vector-only implementation could accept, and which list item (L306-313) would catch it.
import sys
md = open(sys.argv[1]).read().split('\n')
items = [l for l in md[303:313] if l.startswith('- ')]
print("required vector items:", len(items))
for i, l in enumerate(items, 1):
    hits = [w for w in ('key_data', 'length', 'size', 'short', 'long', 'bytes') if w in l]
    print(" %d. mentions %s" % (i, hits or 'none of key_data/length/size/short/long/bytes'))
