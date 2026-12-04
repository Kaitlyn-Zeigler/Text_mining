# Text Mining Project

For this project, I wanted to conduct some text analysis on one of my favorite books: Little Women
by Louisa May Alcott. I decided to use Sentiment Analysis and Latent Dirichlet Allocation (LDA) as
my main methods of text mining, and (though I've read the book several times) I learned 
a lot of new and surprising information from doing so.

To begin, I had to clean up the dataset. It was organized as lines of text that I needed to breakdown 
into the separate words using unnest_tokens. This gave me a nicer table with a single column that
contained each word in the book. From here, I added a chapter column so that I would be know which words
were present in each chapter (this will be important for my later sentiment analysis) and I removed all 
stopwords since those don't convey as much meaningful information. Before diving into my sentiment analysis, 
I decided to plot the book's 15 most-used words and the results were as expected. The book follows four sisters 
and their neighbor, and the top 5 words were each of these characters names. Other top words included: mother, 
home, girls, and love (all of these words make sense considering the book's plot).

Starting my sentiment analysis, I looked at each of the 47 chapters and counted the total number of "positive"
words and the total number of "negative" words for each (I used the Bing lexicon for this step). Then for each
chapter I subtracted the total negatives from the total positives to get an overall sentiment value and plotted this
value on a bar graph. This allowed me to visualize the sentiment progression over the course of the book as I
could see if a chapter was more positive or more negative and to what extent (some of the chapters were more neutral, having a value
close to 0). From these results, I was surprised to find that some of the chapters I thought would be very negative (like 
Chapter 40 where Beth dies) were positive overall. This highlights some of the limitations of sentiment analysis since context
is not considered when applying a negative/positive assessment. Though Chapter 40 is quite sad, it uses words like "love", 
"peaceful", "quiet", "kind", "sweet", etc. so it's sentiment is higher. It doesn't know that these words are being used in
 mourning. Overall, the book has more positive chapters than negative ones, especially towards the second half. For
 some further analysis, I plotted the top 15 most common positive and negative words in the novel. The most used positive word
 was "love" which was not surprising nor was the top negative word of "poor" (as the March sisters grow up poor and face challenges
 because of it). "Miss" was also a top negative word though I don't believe the book is usually using it in the way of
 missing someone/something but rather as a title (which would be neutral).
 
For the LDA, I decided to remove character names since they were dominating every topic no matter how
many I would create, and I was hoping to find the book's main themes or subjects through these topics. I then 
conducted LDA to find two topics and plotted the top 15 words for each. The topics still had some overlap with
"mother" appearing in both, but the rest of the words were distinct for each. Despite this, I'm not quite sure
what each topic could potentially represent, neither seem to have a distinct theme overall. Topic 2 seems to 
have more "love" words including "love", "dear", "heart". Otherwise, there isn't too much of a pattern that I
can distinguish. For example, topic 2 has body words like "eyes", "heart", and "hand" but topic 1 has
"head" and "hair". Finally, I only chose two topics since for three or more topics, there was a lot of overlap between
them, most sharing the same top words.
 