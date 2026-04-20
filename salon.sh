#!/bin/bash
PSQL="psql -U freecodecamp -d salon -t --no-align -c"

MENU() {
SERVICE=$($PSQL "SELECT service_id, name FROM services ORDER BY service_id")
echo "$SERVICE" | while IFS="|" read ID NAME
do
  echo -e "$ID) $NAME"
done
echo "Select services"
read SERVICE_ID_SELECTED

SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED")
if [[ -z $SERVICE_NAME ]];then
  echo "no service available"
  MENU 
  return
fi

echo "Enter your phone number"
read CUSTOMER_PHONE
CUSTOMER_NAME="$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")"

if [[ -z $CUSTOMER_NAME ]];then
  echo "enter your name" 
  read CUSTOMER_NAME
  $PSQL "INSERT INTO customers(name, phone) VALUES('$CUSTOMER_NAME','$CUSTOMER_PHONE')"
fi
CUSTOMER_ID=$($PSQL "SELECT customer_id from customers WHERE phone='$CUSTOMER_PHONE'")
echo "enter your time for appointment"
read SERVICE_TIME

$PSQL "INSERT INTO appointments(customer_id,service_id,time) VALUES($CUSTOMER_ID,$SERVICE_ID_SELECTED,'$SERVICE_TIME')"
echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."

} 
MENU