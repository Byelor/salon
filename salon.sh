#!/bin/bash
#Salon appointment Schedular

PSQL="psql --username=freecodecamp --dbname=salon -tc"

echo -e "~~~~~ MY SALON ~~~~~

Welcome to My Salon, how can I help you?\n"
#main menu function
MAIN_MENU()
{

  if [[ $1 ]]
  then
    echo -e $1
  fi

SERVICES=$($PSQL "SELECT * FROM services;")
echo "$SERVICES" | while IFS=" | " read SERVICE_ID SERVICE 
  do

    echo "$SERVICE_ID) $SERVICE"
  done
  read SERVICE_ID_SELECTED

  if [[ ! $SERVICE_ID_SELECTED =~ [0-9]+ ]] 
  then
    MAIN_MENU "\nI could not find that service. What would you like today?"
  else

    #check for service
    SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = '$SERVICE_ID_SELECTED';")
    SERVICE_NAME=$(echo "$SERVICE_NAME" | sed 's/ //g')
    #if not found
    if [[ -z $SERVICE_NAME ]]
    then
        #main menu 
        MAIN_MENU "\nI could not find that service. What would you like today?"
    else
        #get phone_id
      echo -e "\nWhat's your phone number?"
      read CUSTOMER_PHONE
      #if not found
      CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")
      if [[ -z $CUSTOMER_ID ]]
      then
        #get name
        echo -e "\nI don't have a record for that phone number, what's your name?"
        read CUSTOMER_NAME
        #create new user
        INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME', '$CUSTOMER_PHONE');")
        CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE';")
      fi

      CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE customer_id = '$CUSTOMER_ID'")
      CUSTOMER_NAME=$(echo "$CUSTOMER_NAME" | sed 's/ //g')
      #get time
      echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
      read SERVICE_TIME
      #create appointment
    INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME');")
    echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."
    fi
    
    
  fi

}


#service function
MAIN_MENU



