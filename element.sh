#!/bin/bash
#sed -i '1s/^/#!/bin\/bash\n/' element.sh
PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# If no argument provided
if [[ -z $1 ]]; then
  echo "Please provide an element as an argument."
  exit 0
fi

ARG="$1"

# Determine whether arg is an integer (atomic number) or not
if [[ $ARG =~ ^[0-9]+$ ]]; then
  QUERY="SELECT e.atomic_number,e.name,e.symbol,t.type,p.atomic_mass,p.melting_point_celsius,p.boiling_point_celsius
         FROM elements e
         JOIN properties p ON e.atomic_number = p.atomic_number
         JOIN types t ON p.type_id = t.type_id
         WHERE e.atomic_number = $ARG;"
else
  # Try matching symbol or name case-insensitively
  # Use lower comparisons to be case-insensitive
  SAFE_ARG=$(echo "$ARG" | sed "s/'/''/g")
  QUERY="SELECT e.atomic_number,e.name,e.symbol,t.type,p.atomic_mass,p.melting_point_celsius,p.boiling_point_celsius
         FROM elements e
         JOIN properties p ON e.atomic_number = p.atomic_number
         JOIN types t ON p.type_id = t.type_id
         WHERE lower(e.symbol) = lower('$SAFE_ARG') OR lower(e.name) = lower('$SAFE_ARG')
         LIMIT 1;"
fi

RESULT=$($PSQL "$QUERY")

if [[ -z $RESULT ]]; then
  echo "I could not find that element in the database."
  exit 0
fi

# RESULT fields are: atomic_number|name|symbol|type|atomic_mass|melting_point|boiling_point
IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELT BOIL <<< "$RESULT"

# Format output exactly as required
echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELT celsius and a boiling point of $BOIL celsius."
