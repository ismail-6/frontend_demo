package database

import (
	"learning-app-backend/models"
	"log"

	"gorm.io/driver/sqlite"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

var DB *gorm.DB

func InitDatabase() {
	var err error

	// Initialize SQLite database
	DB, err = gorm.Open(sqlite.Open("learning_app.db"), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Info),
	})

	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}

	log.Println("Database connection established")

	// Auto-migrate models
	err = DB.AutoMigrate(
		&models.User{},
		&models.Chapter{},
		&models.Video{},
		&models.QuizQuestion{},
		&models.Progress{},
	)

	if err != nil {
		log.Fatal("Failed to migrate database:", err)
	}

	log.Println("Database migration completed")

	// Seed initial data
	SeedData()
}

func SeedData() {
	// Check if data already exists
	var count int64
	DB.Model(&models.Chapter{}).Count(&count)

	if count > 0 {
		log.Println("Database already seeded, skipping...")
		return
	}

	log.Println("Seeding database with initial data...")

	// Create Chapters
	chapters := []models.Chapter{
		{
			Title:       "Introduction to Programming",
			Description: "Learn the basics of programming concepts and logic",
			OrderIndex:  1,
		},
		{
			Title:       "Data Structures Fundamentals",
			Description: "Understanding arrays, lists, and basic data structures",
			OrderIndex:  2,
		},
		{
			Title:       "Algorithms and Problem Solving",
			Description: "Master common algorithms and problem-solving techniques",
			OrderIndex:  3,
		},
	}

	for _, chapter := range chapters {
		DB.Create(&chapter)
	}

	// Create Videos for each chapter
	videos := []models.Video{
		{
			ChapterID:       1,
			Title:           "What is Programming?",
			VideoURL:        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4",
			DurationSeconds: 596,
		},
		{
			ChapterID:       2,
			Title:           "Understanding Data Structures",
			VideoURL:        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ElephantsDream.mp4",
			DurationSeconds: 653,
		},
		{
			ChapterID:       3,
			Title:           "Algorithm Design Patterns",
			VideoURL:        "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/ForBiggerBlazes.mp4",
			DurationSeconds: 15,
		},
	}

	for _, video := range videos {
		DB.Create(&video)
	}

	// Create Quiz Questions for Chapter 1
	quizCh1 := []models.QuizQuestion{
		{
			ChapterID:     1,
			QuestionText:  "What is a variable in programming?",
			OptionA:       "A fixed value that never changes",
			OptionB:       "A container for storing data values",
			OptionC:       "A type of loop",
			OptionD:       "A programming language",
			CorrectAnswer: "B",
			OrderIndex:    0,
		},
		{
			ChapterID:     1,
			QuestionText:  "Which of the following is a programming paradigm?",
			OptionA:       "Object-Oriented Programming",
			OptionB:       "Database Management",
			OptionC:       "Network Protocol",
			OptionD:       "User Interface Design",
			CorrectAnswer: "A",
			OrderIndex:    1,
		},
		{
			ChapterID:     1,
			QuestionText:  "What does 'debugging' mean?",
			OptionA:       "Writing new code",
			OptionB:       "Finding and fixing errors in code",
			OptionC:       "Deleting old code",
			OptionD:       "Compiling code",
			CorrectAnswer: "B",
			OrderIndex:    2,
		},
		{
			ChapterID:     1,
			QuestionText:  "What is the purpose of comments in code?",
			OptionA:       "To make code run faster",
			OptionB:       "To explain code to humans",
			OptionC:       "To create variables",
			OptionD:       "To fix bugs",
			CorrectAnswer: "B",
			OrderIndex:    3,
		},
		{
			ChapterID:     1,
			QuestionText:  "What is an algorithm?",
			OptionA:       "A programming language",
			OptionB:       "A step-by-step procedure to solve a problem",
			OptionC:       "A type of computer",
			OptionD:       "A database",
			CorrectAnswer: "B",
			OrderIndex:    4,
		},
	}

	// Create Quiz Questions for Chapter 2
	quizCh2 := []models.QuizQuestion{
		{
			ChapterID:     2,
			QuestionText:  "What is an array?",
			OptionA:       "A collection of elements of the same type",
			OptionB:       "A single variable",
			OptionC:       "A loop structure",
			OptionD:       "A function",
			CorrectAnswer: "A",
			OrderIndex:    0,
		},
		{
			ChapterID:     2,
			QuestionText:  "Which data structure follows LIFO (Last In First Out)?",
			OptionA:       "Queue",
			OptionB:       "Array",
			OptionC:       "Stack",
			OptionD:       "Tree",
			CorrectAnswer: "C",
			OrderIndex:    1,
		},
		{
			ChapterID:     2,
			QuestionText:  "What is the time complexity of accessing an element in an array by index?",
			OptionA:       "O(n)",
			OptionB:       "O(log n)",
			OptionC:       "O(1)",
			OptionD:       "O(n²)",
			CorrectAnswer: "C",
			OrderIndex:    2,
		},
		{
			ChapterID:     2,
			QuestionText:  "Which data structure uses nodes with links?",
			OptionA:       "Array",
			OptionB:       "Linked List",
			OptionC:       "String",
			OptionD:       "Integer",
			CorrectAnswer: "B",
			OrderIndex:    3,
		},
		{
			ChapterID:     2,
			QuestionText:  "What does 'enqueue' operation do in a queue?",
			OptionA:       "Removes an element from front",
			OptionB:       "Adds an element to the rear",
			OptionC:       "Sorts the elements",
			OptionD:       "Clears the queue",
			CorrectAnswer: "B",
			OrderIndex:    4,
		},
	}

	// Create Quiz Questions for Chapter 3
	quizCh3 := []models.QuizQuestion{
		{
			ChapterID:     3,
			QuestionText:  "What is the purpose of a sorting algorithm?",
			OptionA:       "To delete data",
			OptionB:       "To arrange data in a specific order",
			OptionC:       "To encrypt data",
			OptionD:       "To compress data",
			CorrectAnswer: "B",
			OrderIndex:    0,
		},
		{
			ChapterID:     3,
			QuestionText:  "Which algorithm uses 'divide and conquer' strategy?",
			OptionA:       "Bubble Sort",
			OptionB:       "Linear Search",
			OptionC:       "Merge Sort",
			OptionD:       "Selection Sort",
			CorrectAnswer: "C",
			OrderIndex:    1,
		},
		{
			ChapterID:     3,
			QuestionText:  "What is binary search used for?",
			OptionA:       "Searching in unsorted arrays",
			OptionB:       "Searching in sorted arrays efficiently",
			OptionC:       "Sorting arrays",
			OptionD:       "Deleting elements",
			CorrectAnswer: "B",
			OrderIndex:    2,
		},
		{
			ChapterID:     3,
			QuestionText:  "What does 'Big O notation' represent?",
			OptionA:       "The size of code",
			OptionB:       "The complexity of an algorithm",
			OptionC:       "The number of variables",
			OptionD:       "The programming language version",
			CorrectAnswer: "B",
			OrderIndex:    3,
		},
		{
			ChapterID:     3,
			QuestionText:  "What is recursion?",
			OptionA:       "A loop that never ends",
			OptionB:       "A function that calls itself",
			OptionC:       "A type of variable",
			OptionD:       "An error in code",
			CorrectAnswer: "B",
			OrderIndex:    4,
		},
	}

	// Insert all quiz questions
	for _, q := range quizCh1 {
		DB.Create(&q)
	}
	for _, q := range quizCh2 {
		DB.Create(&q)
	}
	for _, q := range quizCh3 {
		DB.Create(&q)
	}

	log.Println("Database seeded successfully!")
}
