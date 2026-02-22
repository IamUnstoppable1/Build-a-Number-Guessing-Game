#!/bin/bash

# ใช้ตัวแปร PSQL เพื่อเชื่อมต่อ Database (ใส่ --no-align เพื่อป้องกันช่องว่างส่วนเกิน)
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# 1. รับชื่อ Username
echo "Enter your username:"
read USERNAME

# ตรวจสอบว่ามีชื่อนี้ในระบบหรือไม่
USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")

if [[ -z $USER_ID ]]
then
  # กรณีเป็นผู้เล่นใหม่
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # บันทึกผู้เล่นใหม่ลง Database
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME')")
  # ดึง USER_ID ของผู้เล่นใหม่มาเก็บไว้
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME'")
else
  # กรณีเป็นผู้เล่นเก่า ดึงสถิติออกมา
  GAMES_PLAYED=$($PSQL "SELECT COUNT(game_id) FROM games WHERE user_id=$USER_ID")
  BEST_GAME=$($PSQL "SELECT MIN(guesses) FROM games WHERE user_id=$USER_ID")
  
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# 2. เริ่มเกมทายตัวเลข
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"

# ใช้ while read เพื่อรับค่าแบบต่อเนื่อง ซึ่งทำงานได้ดีกับระบบ Test ของ FCC
while read GUESS
do
  # เช็กว่าสิ่งที่พิมพ์มาเป็นตัวเลข (Integer) หรือไม่
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    # ถ้าระบุตัวเลขถูกต้อง ให้นับจำนวนครั้งที่ทาย
    ((GUESS_COUNT++))
    
    if (( GUESS == SECRET_NUMBER ))
    then
      # ทายถูก!
      echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"
      # บันทึกสถิติเกมนี้ลง Database
      INSERT_GAME_RESULT=$($PSQL "INSERT INTO games(user_id, guesses) VALUES($USER_ID, $GUESS_COUNT)")
      break
    elif (( GUESS > SECRET_NUMBER ))
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done