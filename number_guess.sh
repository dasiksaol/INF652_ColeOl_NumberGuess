#!/bin/bash


# Connect to DB
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

RANDOM_NUMBER=$(( RANDOM % 1000 + 1 ))


# User Data
echo "Enter your username:"
read NAME

USER=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$NAME';")

if [[ -z $USER ]];
then
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$NAME');")
  echo "Welcome, $NAME! It looks like this is your first time here."
else
  GAMES_PLAYED=$(echo $USER | cut -d'|' -f1)
  BEST_GAME=$(echo $USER | cut -d'|' -f2)
  echo "Welcome back, $NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Guessing Section
echo "Guess the secret number between 1 and 1000:"
read GUESS
GUESS_COUNT=1

while [[ $GUESS != $RANDOM_NUMBER ]];
do
  if [[ ! $GUESS =~ ^[0-9]+$ ]];
  then
    echo "That is not an integer, guess again:"
  elif [[ $GUESS -gt $RANDOM_NUMBER ]];
  then 
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi

  read GUESS
  (( GUESS_COUNT++ ))
done

echo "You guessed it in $GUESS_COUNT tries. The secret number was $RANDOM_NUMBER. Nice job!"

# Update database
CURRENT_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$NAME'")
GAMES_PLAYED=$(echo $CURRENT_DATA | cut -d'|' -f1)
BEST_GAME=$(echo $CURRENT_DATA | cut -d'|' -f2)

NEW_GAMES=$(( GAMES_PLAYED + 1 ))

if [[ -z $BEST_GAME ]] || [[ $GUESS_COUNT -lt $BEST_GAME ]]; then
  UPDATE=$($PSQL "UPDATE users SET games_played=$NEW_GAMES, best_game=$GUESS_COUNT WHERE username='$NAME'")
else
  UPDATE=$($PSQL "UPDATE users SET games_played=$NEW_GAMES WHERE username='$NAME'")
fi