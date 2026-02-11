from rockstar import RockStar
import os

# Get number of days: env var → 3 (default)
days = int(os.environ.get("ROCK_DAYS", 3))

rock_it_drago = RockStar(days=days)
rock_it_drago.make_me_a_rockstar()

print("Rocked for " + str(days) + " days.")
