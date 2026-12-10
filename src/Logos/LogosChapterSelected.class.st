"
I am the internal announcement of the Logos browsing flow: when a chapter is selected in the book tree, LogosBookView announces me carrying the selected LogosChapter so the LogosEditorView can load its text.
"
Class {
	#name : 'LogosChapterSelected',
	#superclass : 'PulsarAnnouncement',
	#instVars : [
		'chapter'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosChapterSelected class >> on: aLogosChapter [

	^ self new
		  chapter: aLogosChapter;
		  yourself
]

{ #category : 'accessing' }
LogosChapterSelected >> chapter [

	^ chapter
]

{ #category : 'accessing' }
LogosChapterSelected >> chapter: aLogosChapter [

	chapter := aLogosChapter
]
