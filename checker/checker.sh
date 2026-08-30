#!/bin/bash

echo "=========================== Tema 3 / PCLP2 / 2026 =========================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
cd "$ROOT_DIR" || { echo -e "Can't find root folder!"; exit 1; }

TASKS=("task1" "task2" "task3" "task4" "task5_bonus")

for TASK in "${TASKS[@]}"; do
	if [ -d "src/$TASK" ]; then
		# clean then make
		make clean -C "src/$TASK" > /dev/null
		make -C "src/$TASK" > /dev/null
		
		if [ $? -ne 0 ]; then
			echo "Compilation failed for $TASK!"
			exit 1
		fi
	else
		echo "Directory src/$TASK not found!"
		exit 1
	fi
done

TOTAL_SCORE=0


echo "----------------------------- TASK 1 ------------------------------"
TASK1_SCORE=0
NUM_TESTS=5
POINTS_PER_TEST=4

# move to task dir
cd src/task1
# make output dir
mkdir -p output

if [ ! -f "./my_vector_checker" ]; then
	echo -e "Checker not found\n"
else
	for (( i=1; i<= NUM_TESTS; i++ )) do

		timeout 4s valgrind -q --leak-check=full --error-exitcode=1 ./my_vector_checker $i > output/my_vector$i.out 2> /dev/null
		EXIT_CODE=$?

		if [ $EXIT_CODE -eq 0 ]; then
			if diff ref/my_vector$i.ref output/my_vector$i.out  > /dev/null 2>&1; then
				printf "Test %02d--------------------------------------------------PASSED: %dp\n" $i $POINTS_PER_TEST
				TASK1_SCORE=$((TASK1_SCORE + POINTS_PER_TEST))
			else
				printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
			fi
		elif [ $EXIT_CODE -eq 1 ]; then
			printf "Test %02d-------------------------------------FAILED ( Valgrind ): 0p\n" $i
		elif [ $EXIT_CODE -eq 124 ]; then
			printf "Test %02d-------------------------------------FAILED (Time Limit): 0p\n" $i
		elif [ $EXIT_CODE -eq 139 ]; then
			printf "Test %02d-------------------------------------FAILED (Seg  Fault): 0p\n" $i
		else
			printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
		fi
	
	done
fi

TOTAL_SCORE=$((TOTAL_SCORE + TASK1_SCORE))

printf -- "----------------------- TASK 1 SCORE: %d/20 ------------------------\n\n" $TASK1_SCORE

# cleaning
make clean > /dev/null

# return to root dir
cd ../../

echo "----------------------------- TASK 2 ------------------------------"
TASK2_SCORE=0
NUM_TESTS=5
POINTS_PER_TEST=4

# move to task dir
cd src/task2
# make output dir
mkdir -p output

if [ ! -f "./reverse_polish_notation_checker" ]; then
	echo -e "Checker not found\n"
else
	for (( i=1; i<= NUM_TESTS; i++ )) do

		timeout 4s valgrind -q --leak-check=full --error-exitcode=1 ./reverse_polish_notation_checker $i > output/reverse_polish_notation$i.out 2> /dev/null
		EXIT_CODE=$?

		if [ $EXIT_CODE -eq 0 ]; then
			if diff ref/reverse_polish_notation$i.ref output/reverse_polish_notation$i.out > /dev/null 2>&1; then
				printf "Test %02d--------------------------------------------------PASSED: %dp\n" $i $POINTS_PER_TEST
				TASK2_SCORE=$((TASK2_SCORE + POINTS_PER_TEST))
			else
				printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
			fi
		elif [ $EXIT_CODE -eq 1 ]; then
			printf "Test %02d-------------------------------------FAILED ( Valgrind ): 0p\n" $i
		elif [ $EXIT_CODE -eq 124 ]; then
			printf "Test %02d-------------------------------------FAILED (Time Limit): 0p\n" $i
		elif [ $EXIT_CODE -eq 139 ]; then
			printf "Test %02d-------------------------------------FAILED (Seg  Fault): 0p\n" $i
		else
			printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
		fi
	
	done
fi

TOTAL_SCORE=$((TOTAL_SCORE + TASK2_SCORE))

printf -- "----------------------- TASK 2 SCORE: %d/20 ------------------------\n\n" $TASK2_SCORE

# cleaning
make clean > /dev/null

# return to root dir
cd ../../

echo "----------------------------- TASK 3 ------------------------------"
TASK3_SCORE=0
NUM_TESTS=5
POINTS_PER_TEST=4

# move to task dir
cd src/task3
# make output dir
mkdir -p output

if [ ! -f "./my_printf_checker" ]; then
	echo -e "Checker not found\n"
else
	for (( i=1; i<= NUM_TESTS; i++ )) do

		timeout 4s valgrind -q --leak-check=full --error-exitcode=1 ./my_printf_checker $i > output/my_printf$i.out 2> /dev/null
		EXIT_CODE=$?

		if [ $EXIT_CODE -eq 0 ]; then
			if diff ref/my_printf$i.ref output/my_printf$i.out > /dev/null 2>&1; then
				printf "Test %02d--------------------------------------------------PASSED: %dp\n" $i $POINTS_PER_TEST
				TASK3_SCORE=$((TASK3_SCORE + POINTS_PER_TEST))
			else
				printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
			fi
		elif [ $EXIT_CODE -eq 1 ]; then
			printf "Test %02d-------------------------------------FAILED ( Valgrind ): 0p\n" $i
		elif [ $EXIT_CODE -eq 124 ]; then
			printf "Test %02d-------------------------------------FAILED (Time Limit): 0p\n" $i
		elif [ $EXIT_CODE -eq 139 ]; then
			printf "Test %02d-------------------------------------FAILED (Seg  Fault): 0p\n" $i
		else
			printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
		fi
	
	done
fi

TOTAL_SCORE=$((TOTAL_SCORE + TASK3_SCORE))

printf -- "----------------------- TASK 3 SCORE: %d/20 ------------------------\n\n" $TASK3_SCORE

# cleaning
make clean > /dev/null

# return to root dir
cd ../../

echo "--------------------------- TASK 4 - 1 ----------------------------"
TASK4_1_SCORE=0
NUM_TESTS=5
NUM_TESTS_TASK4_1=$NUM_TESTS
POINTS_PER_TEST=1

# move to task dir
cd src/task4
# make output dir
mkdir -p output

if [ ! -f "./langford_checker" ]; then
	echo -e "Checker not found\n"
else
	for (( i=1; i<= NUM_TESTS; i++ )) do

		timeout 4s valgrind -q --leak-check=full --error-exitcode=1 ./langford_checker $i > output/langford$i.out 2> /dev/null
		EXIT_CODE=$?

		if [ $EXIT_CODE -eq 0 ]; then
			if diff ref/langford$i.ref output/langford$i.out > /dev/null 2>&1; then
				printf "Test %02d--------------------------------------------------PASSED: %dp\n" $i $POINTS_PER_TEST
				TASK4_1_SCORE=$((TASK4_1_SCORE + POINTS_PER_TEST))
			else
				printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
			fi
		elif [ $EXIT_CODE -eq 1 ]; then
			printf "Test %02d-------------------------------------FAILED ( Valgrind ): 0p\n" $i
		elif [ $EXIT_CODE -eq 124 ]; then
			printf "Test %02d-------------------------------------FAILED (Time Limit): 0p\n" $i
		elif [ $EXIT_CODE -eq 139 ]; then
			printf "Test %02d-------------------------------------FAILED (Seg  Fault): 0p\n" $i
		else
			printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
		fi
	
	done
fi

TOTAL_SCORE=$((TOTAL_SCORE + TASK4_1_SCORE))

printf -- "---------------------- TASK 4 - 1 SCORE: %d/5 ----------------------\n\n" $TASK4_1_SCORE

echo "--------------------------- TASK 4 - 2 ----------------------------"
TASK4_2_SCORE=0
NUM_TESTS=5
POINTS_PER_TEST=5

if [ ! -f "./langford_checker" ]; then
	echo -e "Checker not found\n"
else
	for (( i=1; i<= NUM_TESTS; i++ )) do

		TEST_NUM=$((i + NUM_TESTS_TASK4_1))
		timeout 4s valgrind -q --leak-check=full --error-exitcode=1 ./langford_checker $TEST_NUM > output/langford$TEST_NUM.out 2> /dev/null
		EXIT_CODE=$?

		if [ $EXIT_CODE -eq 0 ]; then
			if diff ref/langford$TEST_NUM.ref output/langford$TEST_NUM.out > /dev/null 2>&1; then
				printf "Test %02d--------------------------------------------------PASSED: %dp\n" $i $POINTS_PER_TEST
				TASK4_2_SCORE=$((TASK4_2_SCORE + POINTS_PER_TEST))
			else
				printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
			fi
		elif [ $EXIT_CODE -eq 1 ]; then
			printf "Test %02d-------------------------------------FAILED ( Valgrind ): 0p\n" $i
		elif [ $EXIT_CODE -eq 124 ]; then
			printf "Test %02d-------------------------------------FAILED (Time Limit): 0p\n" $i
		elif [ $EXIT_CODE -eq 139 ]; then
			printf "Test %02d-------------------------------------FAILED (Seg  Fault): 0p\n" $i
		else
			printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
		fi
	
	done
fi

TOTAL_SCORE=$((TOTAL_SCORE + TASK4_2_SCORE))

printf -- "--------------------- TASK 4 - 2 SCORE: %d/25 ----------------------\n\n" $TASK4_2_SCORE

# cleaning
make clean > /dev/null

# return to root dir
cd ../../

echo "------------------------- TASK 5 - BONUS --------------------------"
BONUS_SCORE=0
NUM_TESTS=10
POINTS_PER_TEST=2

# move to task dir
cd src/task5_bonus
# make output dir
mkdir -p output

if [ ! -f "./bonus_checker" ]; then
	echo -e "Checker not found\n"
else
	for (( i=1; i<= NUM_TESTS; i++ )) do

		timeout 4s valgrind -q --leak-check=full --error-exitcode=1 ./bonus_checker $i > output/bonus$i.out 2> /dev/null
		EXIT_CODE=$?

		if [ $EXIT_CODE -eq 0 ]; then
			if diff ref/bonus$i.ref output/bonus$i.out > /dev/null 2>&1; then
				printf "Test %02d--------------------------------------------------PASSED: %dp\n" $i $POINTS_PER_TEST
				BONUS_SCORE=$((BONUS_SCORE + POINTS_PER_TEST))
			else
				printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
			fi
		elif [ $EXIT_CODE -eq 1 ]; then
			printf "Test %02d-------------------------------------FAILED ( Valgrind ): 0p\n" $i
		elif [ $EXIT_CODE -eq 124 ]; then
			printf "Test %02d-------------------------------------FAILED (Time Limit): 0p\n" $i
		elif [ $EXIT_CODE -eq 139 ]; then
			printf "Test %02d-------------------------------------FAILED (Seg  Fault): 0p\n" $i
		else
			printf "Test %02d-------------------------------------FAILED (Wrong  Ans): 0p\n" $i
		fi
	
	done
fi

printf -- "------------------------ BONUS SCORE: %d/20 ------------------------\n\n" $BONUS_SCORE

# cleaning
make clean > /dev/null

# return to root dir
cd ../../

echo "----------------------------- LINTER ------------------------------"

LINTER_SCORE=10
LINTER_FAILED=0

ASM_FILES=$(find "$ROOT_DIR/src" -name "*.asm")

if [ -z "$ASM_FILES" ]; then
	echo "where are the .asm files bro"
	LINTER_FAILED=1
else
	for FILE in $ASM_FILES; do
		# run the linter
		LINTER_OUT=$(PYTHONPATH="$ROOT_DIR" python3 "$ROOT_DIR/checker/linter/linter-script-file" "$FILE" 2>&1)

		# check if anything was printed
		if [ -n "$LINTER_OUT" ]; then
			echo "Linter warnings in $FILE:"
			echo "$LINTER_OUT"
			LINTER_FAILED=1
		fi
	done
fi

if [ $LINTER_FAILED -eq 1 ]; then
	LINTER_SCORE=0
fi


printf -- "------------------------ LINTER SCORE: %d/10 -----------------------\n\n" $LINTER_SCORE

TOTAL_SCORE=$((TOTAL_SCORE + LINTER_SCORE))

BONUS_SCORE=$((BONUS_SCORE * TOTAL_SCORE / 100))

TOTAL_SCORE=$((TOTAL_SCORE + BONUS_SCORE))

printf -- "------------------------ TOTAL SCORE: %d/100 -----------------------\n\n" $TOTAL_SCORE

printf "Total:%d/100\n" $TOTAL_SCORE

if [ "$1" == "-clean" ]; then
	find src/ -type f -name "*.out" -delete
fi
