from pyspark.sql import SparkSession

if __name__ == "__main__":
    # Initialize a Spark session
    spark = SparkSession.builder.appName("GoodbyeWorld").getOrCreate()

    # Print "Goodbye, World"
    print("Goodbye, World")

    # Stop the Spark session
    spark.stop()