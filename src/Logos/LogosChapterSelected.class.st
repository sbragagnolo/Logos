"
I am the internal announcement of the Logos browsing flow: when a chapter is selected in the book tree, LogosBookView announces me carrying the selected LogosChapter so the LogosEditorView can load its text.
"
Class {
	#name : 'LogosChapterSelected',
	#superclass : 'PulsarAnnouncement',
	#instVars : [
		'chapter',
		'book'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosChapterSelected class >> on: aLogosChapter [

	                                                                                       ^ self on: aLogosChapter book: nil
]

{ #category : 'instance creation' }
LogosChapterSelected class >> on: aLogosChapter book: aLogosBook [

	                                                                                     ^ self new
		                                                                                       chapter: aLogosChapter;
		                                                                                       book: aLogosBook;
		                                                                                       yourself
]

{ #category : 'accessing' }
LogosChapterSelected >> book [

	                                                                                     ^ book
]

{ #category : 'accessing' }
LogosChapterSelected >> book: aLogosBook [

	                                                                                     book := aLogosBook
]

{ #category : 'accessing' }
LogosChapterSelected >> chapter [

	^ chapter
]

{ #category : 'accessing' }
LogosChapterSelected >> chapter: aLogosChapter [

	chapter := aLogosChapter
]
