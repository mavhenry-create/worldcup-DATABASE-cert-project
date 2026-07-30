#! /bin/bash

if [[ $1 == "test" ]]
then
  PSQL="psql --username=postgres --dbname=worldcuptest -t --no-align -c"
else
  PSQL="psql --username=freecodecamp --dbname=worldcup -t --no-align -c"
fi

# Do not change code above this line. Use the PSQL variable above to query your database.
echo $($PSQL "TRUNCATE games, teams RESTART IDENTITY;")
cat games.csv | while IFS="," read YEAR ROUND WINNER OPPONENT WINNER_GOALS OPPONENT_GOALS
do
  if [[ $YEAR != "year" ]]
  then
    WINNER_FORMAT=$(echo "$WINNER" | sed "s/'/''/g")
    OPPONENT_FORMAT=$(echo "$OPPONENT" | sed "s/'/''/g")
  
    for TEAM in "$WINNER_FORMAT" "$OPPONENT_FORMAT"
    do
      if [[ -z $($PSQL "SELECT team_id FROM teams WHERE name = '$TEAM'") ]]
      then
        $PSQL "INSERT INTO teams(name) VALUES('$TEAM')"
      fi
    done

  WINNER_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$WINNER_FORMAT'")
  OPPONENT_ID=$($PSQL "SELECT team_id FROM teams WHERE name = '$OPPONENT_FORMAT'")

  $PSQL "INSERT INTO games(year, round, winner_id, opponent_id, winner_goals, opponent_goals) VALUES($YEAR, '$ROUND', $WINNER_ID, $OPPONENT_ID, $WINNER_GOALS, $OPPONENT_GOALS)"
 fi
done