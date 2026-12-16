"
I am announced after a markdown document was applied to the model and flushed to disk: the saved entity, its book, the previously stored markdown and the new markdown. Agents or integrations subscribe to me to analyze what changed.
"
Class {
	#name : 'LogosDocumentSaved',
	#superclass : 'PulsarAnnouncement',
	#instVars : [
		'entity',
		'book',
		'oldContent',
		'newContent'
	],
	#category : 'Logos-Announcements',
	#package : 'Logos',
	#tag : 'Announcements'
}

{ #category : 'instance creation' }
LogosDocumentSaved class >> on: anEntity book: aLogosBook newContent: aNewContent [

	^ self
		  on: anEntity
		  book: aLogosBook
		  oldContent: ''
		  newContent: aNewContent
]

{ #category : 'instance creation' }
LogosDocumentSaved class >> on: anEntity book: aLogosBook oldContent: anOldContent newContent: aNewContent [

	^ self new
		  entity: anEntity;
		  book: aLogosBook;
		  oldContent: anOldContent;
		  newContent: aNewContent;
		  yourself
]

{ #category : 'accessing' }
LogosDocumentSaved >> book [

	^ book
]

{ #category : 'accessing' }
LogosDocumentSaved >> book: anObject [

	book := anObject
]

{ #category : 'accessing' }
LogosDocumentSaved >> entity [

	^ entity
]

{ #category : 'accessing' }
LogosDocumentSaved >> entity: anObject [

	entity := anObject
]

{ #category : 'accessing' }
LogosDocumentSaved >> newContent [

	^ newContent
]

{ #category : 'accessing' }
LogosDocumentSaved >> newContent: anObject [

	newContent := anObject
]

{ #category : 'accessing' }
LogosDocumentSaved >> oldContent [

	^ oldContent
]

{ #category : 'accessing' }
LogosDocumentSaved >> oldContent: anObject [

	oldContent := anObject
]
