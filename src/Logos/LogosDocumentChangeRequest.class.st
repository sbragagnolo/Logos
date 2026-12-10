"
I am the payload handed to an agent after a markdown document was saved: the saved entity, its book, the previously stored content and the new content, so the agent can work on the difference between the last version and the saved one.
"
Class {
	#name : 'LogosDocumentChangeRequest',
	#superclass : 'Object',
	#instVars : [
		'entity',
		'book',
		'oldContent',
		'newContent'
	],
	#category : 'Logos-Agent',
	#package : 'Logos',
	#tag : 'Agent'
}

{ #category : 'instance creation' }
LogosDocumentChangeRequest class >> entity: anObject book: aLogosBook oldContent: anOldContent newContent: aNewContent [

	^ self new
		entity: anObject;
		book: aLogosBook;
		oldContent: anOldContent;
		newContent: aNewContent;
		yourself

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> book [

	^ book

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> book: aLogosBook [
	book := aLogosBook

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> entity [

	^ entity

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> entity: anObject [
	entity := anObject

]

{ #category : 'protocol' }
LogosDocumentChangeRequest >> entityTitleOrName [

	entity class == LogosCharacter
		ifTrue: [ ^ entity name ].
	^ entity title

]

{ #category : 'protocol' }
LogosDocumentChangeRequest >> kind [

	entity class == LogosCharacter
		ifTrue: [ ^ #character ].
	entity class == LogosEpisode
		ifTrue: [ ^ #episode ].
	^ #chapter

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> newContent [

	^ newContent

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> newContent: aString [
	newContent := aString

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> oldContent [

	^ oldContent

]

{ #category : 'accessing' }
LogosDocumentChangeRequest >> oldContent: aString [
	oldContent := aString

]
