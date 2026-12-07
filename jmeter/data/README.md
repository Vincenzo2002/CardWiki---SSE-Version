# 📄 JMeter input data

`varied.csv` contains 15 search/deck pairs, three for each of the five decks
created by the `dev` profile's
[`DataGenerator.java`](../../backend/src/main/java/at/ac/tuwien/sepm/groupphase/backend/profiles/dev/DataGenerator.java).

| Expected ID | Deck name | Cards |
| --- | --- | --- |
| 1 | Hauptstädte Europas | from `capitals.csv` |
| 2 | Mathematik Demo | from `math.csv` |
| 3 | large test deck | 1,000 |
| 4 | super large test deck | 5,000 |
| 5 | 第3課 | 6 |

The IDs are those expected in an initially empty `dev` database. An existing
database may have different IDs or decks: in that case, adapt the CSV instead
of deleting the database, and use the same database for both versions.

## 🔍 How the file is used

* The searches use different substrings, result sets and Unicode input; each
  deck ID must appear in the first page of its search (`limit=10&offset=0`).
* The runner checks every pair against the running backend before starting
  JMeter, and every request checks the response again.
* Each thread group reads the rows in order and restarts at the end, so every
  deck is used equally over a full pass.

## ✏️ Editing the file

* Use UTF-8 and the header `search,deck_id`.
* Keep each search non-empty and on one line; use positive integer IDs without leading zeros.
* Quote fields that contain commas or quotes, as in normal CSV.
* Repeat a pair only if you want it to weigh more.

Every run saves a copy of the input (`plans/input.csv`) and its SHA-256 in
`metadata.json`. See the [JMeter README](../README.md#run-the-tests) for how to
run the tests.
