#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

if [[ -z $1 ]]
then
  # handle empty argument 
  echo "Please provide an element as an argument."
  exit

# check if $arg is atomic_number, symbol, or name
elif [[ $1 =~ ^-?[0-9]+$ ]] 
then
    SEARCH_TERM=atomic_number

elif [[ $1 =~ ^[A-Z]$ || $1 =~ ^[A-Z][a-z]$ ]]
then
  SEARCH_TERM=symbol

else
  SEARCH_TERM=name
fi

# look up in database 
ELEMENT_DATA=$($PSQL "SELECT (atomic_number, symbol, type, atomic_mass, name, melting_point_celsius, boiling_point_celsius) FROM elements INNER JOIN properties USING (atomic_number) INNER JOIN types USING(type_id) WHERE $SEARCH_TERM = '$1';")

# if not found
if [[ -z $ELEMENT_DATA ]]
then
# output I could not find that element in the database.
  echo "I could not find that element in the database."
  exit
else
  # if found
  # remove parethesis
  echo $ELEMENT_DATA | sed 's/[()]//g' | while IFS="," read ATOMIC_NUMBER SYMBOL TYPE MASS NAME MELTING_POINT BOILING_POINT
  do
  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $MASS amu. $NAME has a melting point of $MELTING_POINT celsius and a boiling point of $BOILING_POINT celsius."
  # output 
  done
fi