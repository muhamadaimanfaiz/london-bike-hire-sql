# London Bike-Hire Demand Analysis

I analysed two weeks of Santander Cycles journey data from Transport for London to answer one question: **where and when does London's bike-hire scheme run short of bikes?**

- **Data:** TfL Santander Cycles journey extract, 17–31 May 2026 (436,202 journeys, 800 start stations)
- **Tools:** SQL (SQLite in DB Browser for SQLite), Tableau Public
- **Dashboard:** [View on Tableau Public](https://public.tableau.com/app/profile/muhamad.aiman.faiz/viz/LondonBike-HireDemandAnalysis/LondonBike-HireDemand17-31May2026TfLSantanderCycles432380journeys)

![Dashboard](images/dashboard.png)

## Questions
1. At what hours and on which days is demand highest?
2. Which stations and routes are busiest?
3. Do weekend journeys last longer than weekday ones?
4. Which stations run out of bikes in the morning rush, and where do the bikes end up?

## Data cleaning
I imported the CSV into SQLite, kept the columns I needed (`sql/00`), then checked the data and built a `clean_journeys` view that every analysis query uses (`sql/01`).

| Rule | Rows removed |
| --- | --- |
| Duplicate rental IDs | 0 |
| Missing start or end station | 0 |
| Journeys under 60 seconds (false starts or re-docked bikes) | 3,503 |
| Journeys over 24 hours (lost or faulty bikes) | 316 |
| Start time outside 17–31 May | 3 |

436,202 rows before, 432,380 after (0.9% removed).

## Findings
**1. Two commuter peaks on working days.** On an average working day 3,334 journeys start between 08:00 and 08:59, and about 3,260 an hour between 17:00 and 18:59. Weekends have no morning peak; demand builds to a flat plateau of about 2,000 journeys an hour from 12:00 to 16:59.

**2. Thursday is the busiest day, not Sunday.** Raw totals make Sunday look busiest (73,444 journeys), but the period contains three Sundays and only two of every other day. Averaged per day, Thursday is busiest (32,813) and Sunday is the quietest (24,481). Monday is also pulled down by the 25 May bank holiday.

**3. The busiest stations are in the parks.** Hyde Park Corner had the most departures (3,313), followed by Waterloo Station 3 (2,270) and Albert Gate, Hyde Park (2,056). The eight most common routes are all round trips inside parks, e.g. Hyde Park Corner back to Hyde Park Corner (1,031 journeys).

**4. Weekend rides are longer.** Average 23.1 minutes at weekends vs 18.4 on weekdays. The median shows the same gap (15.6 vs 13.6 minutes), so it isn't just a few very long rides. Round trips are 4.6% of weekend journeys vs 2.8% on weekdays.

**5. Waterloo empties every morning and the City fills up.** Between 07:00 and 09:59 on working days, Waterloo Station 3 had 1,684 departures but only 23 arrivals, a net loss of about 185 bikes per morning. The three Waterloo stations together lose about 297 bikes a morning: 3 of the 492 stations that lose bikes, but 8.7% of all the bikes lost. The bikes end up at Bank (Queen Street 1: +99 a morning), St James's Square (+75) and Moorfields (+64). In the evening rush the same City stations empty.

## Recommendation
Restock the Waterloo stations (about 300 bikes, mostly Waterloo Station 3) and Argyle Street, Kings Cross, before 07:00 on working days, and clear docks at Bank, St James's Square and Moorfields during the morning so commuters can dock. Those bikes are then in the right place for the evening rush, when the flow reverses.

## Limitations
- Two weeks in late May only, so no seasonal pattern.
- Arrivals in the morning analysis are filtered on start time, so a bike that leaves at 09:55 and docks at 10:05 still counts as a morning arrival.
- Net outflow shows demand, not actual empty stations. TfL already moves bikes by van, and the data can't show riders who found a station empty and gave up.
- Stations are matched by name, so a renamed station would be split in two.

## How to reproduce
1. Download the extract from [cycling.data.tfl.gov.uk](https://cycling.data.tfl.gov.uk) (`usage-stats/444JourneyDataExtract17May2026-31May2026.csv`).
2. In DB Browser for SQLite: **New Database**, then **File > Import > Table from CSV file**, table name `raw_journeys`, with *Column names in first line* ticked.
3. Run the files in `sql/` in order (00 to 05). Each result is saved in `results/`.

## Repository structure
| Folder | Contents |
| --- | --- |
| `sql/` | All queries, in the order I ran them |
| `results/` | Output of every query |
| `tableau_exports/` | Query results exported for the Tableau dashboard |
| `images/` | Dashboard screenshot |

Data: Transport for London open data, used under the TfL open data terms. Powered by TfL Open Data.
