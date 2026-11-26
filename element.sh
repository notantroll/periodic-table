#!/bin/bash

if [[ -z "$1" ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

RESULT=$(psql --username=freecodecamp --dbname=periodic_table -X -t -A -F '|' -v element="$1" <<'SQL'
SELECT atomic_number, name, symbol, type, atomic_mass,
       melting_point_celsius, boiling_point_celsius
FROM elements
JOIN properties USING (atomic_number)
JOIN types USING (type_id)
WHERE atomic_number::TEXT = :'element'
   OR symbol = :'element'
   OR name = :'element';
SQL
)

if [[ -z "$RESULT" ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING_POINT BOILING_POINT <<< "$RESULT"

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
