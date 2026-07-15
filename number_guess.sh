#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generar número aleatorio entre 1 y 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

# Buscar si el usuario ya existe
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  # Mensaje exacto para nuevo usuario
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insertar nuevo usuario
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
else
  # Si existe, parsear estadísticas
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  
  # Remover espacios molestos del output de PSQL
  GAMES_PLAYED_TRIM=$(echo $GAMES_PLAYED | xargs)
  BEST_GAME_TRIM=$(echo $BEST_GAME | xargs)
  
  # Mensaje exacto para usuario recurrente
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED_TRIM games, and your best game took $BEST_GAME_TRIM guesses."
fi

# Iniciar contador de intentos
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"

PLAY_GAME() {
  read USER_GUESS
  ((GUESS_COUNT++))

  # Validar que el input sea un número entero
  if [[ ! $USER_GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    PLAY_GAME
  else
    if [[ $USER_GUESS -eq $SECRET_NUMBER ]]
    then
      # Mensaje exacto de victoria
      echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
      
      # Guardar partida en la base de datos
      if [[ -z $USER_DATA ]]
      then
        # Nuevo usuario
        UPDATE_STATS=$($PSQL "UPDATE users SET games_played=1, best_game=$GUESS_COUNT WHERE username='$USERNAME'")
      else
        # Usuario existente
        NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
        UPDATE_GAMES=$($PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED WHERE username='$USERNAME'")
        
        # Actualizar mejor juego si los intentos actuales son menores
        if [[ $GUESS_COUNT -lt $BEST_GAME ]]
        then
          UPDATE_BEST=$($PSQL "UPDATE users SET best_game=$GUESS_COUNT WHERE username='$USERNAME'")
        fi
      fi
    elif [[ $USER_GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
      PLAY_GAME
    else
      echo "It's higher than that, guess again:"
      PLAY_GAME
    fi
  fi
}

PLAY_GAME
# feat: adding db integration
# feat: adding random gen
# fix: handling inputs validation
# refactor: optimize psql query
