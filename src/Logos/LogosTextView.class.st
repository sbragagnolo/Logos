"
Markdown text view for the content of a book entity (chapter text, character biography or episode narration). It owns the Se editor and the per entity stashing of unsaved text; the host panel wires selection, shortcuts and saving announcements.
"
Class {
	#name : 'LogosTextView',
	#superclass : 'SpPresenter',
	#instVars : [
		'editorPresenter',
		'stashedTexts'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'accessing' }
LogosTextView >> editorPresenter [

	^ editorPresenter
]

{ #category : 'initialization' }
LogosTextView >> initializePresenters [
	"Instantiate the markdown editor."

	stashedTexts := IdentityDictionary new.
	editorPresenter := self instantiate: SeEditorPresenter.
	editorPresenter addStyle: 'editor'.
	editorPresenter language: 'markdown'.
	self layout: (SpBoxLayout newTopToBottom
			 add: editorPresenter expand: true;
			 yourself)
]

{ #category : 'monitoring' }
LogosTextView >> isDirtyFor: anEntity [
	"Answer whether anEntity has unsaved markdown edits (typed here or kept in the stash)."

	anEntity ifNil: [ ^ false ].
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	(stashedTexts at: anEntity ifAbsent: [ nil ])
		ifNil: [ ^ editorPresenter text ~= (anEntity markdownContent ifNil: [ '' ]) ]
		ifNotNil: [ ^ true ]
]

{ #category : 'saving' }
LogosTextView >> refreshContentFor: anEntity [
	"Show the stashed or the stored markdown of anEntity in the editor."

	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	(stashedTexts at: anEntity ifAbsent: [ nil ])
		ifNil: [ editorPresenter text: (anEntity markdownContent ifNil: [ '' ]) ]
		ifNotNil: [ editorPresenter text: (stashedTexts at: anEntity ifAbsent: [ nil ]) ]
]

{ #category : 'saving' }
LogosTextView >> reset [
	"Clear the editor and forget every stash (the host unloads the entity)."

	stashedTexts := IdentityDictionary new.
	editorPresenter text: ''
]

{ #category : 'saving' }
LogosTextView >> saveText: aString for: anEntity book: aLogosBook [
	"Update the markdown document of anEntity and flush it to disk through aLogosBook (an in memory book first takes its default folder); announce the saved document on the view announcer. Answer whether the save happened."

	| oldContent |
	anEntity ifNil: [ ^ false ].
	oldContent := anEntity markdownContent ifNil: [ '' ].
	anEntity markdownContent: aString.
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	stashedTexts removeKey: anEntity ifAbsent: [ nil ].
	aLogosBook notNil ifTrue: [
			aLogosBook ensureRootFolder.
			anEntity persistUsing: aLogosBook ].
	self announcer announce: (LogosDocumentSaved
			 on: anEntity
			 book: aLogosBook
			 oldContent: oldContent
			 newContent: aString).
	^ true
]

{ #category : 'stashing' }
LogosTextView >> stashCurrentTextFor: anEntity [
	"Keep the current editor text for anEntity when it differs from the stored markdown, so switching entities does not lose unsaved edits."

	| currentText |
	anEntity ifNil: [ ^ self ].
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	currentText := editorPresenter text.
	currentText = (anEntity markdownContent ifNil: [ '' ])
		ifTrue: [ stashedTexts removeKey: anEntity ifAbsent: [ nil ] ]
		ifFalse: [ stashedTexts at: anEntity put: currentText ]
]

{ #category : 'accessing' }
LogosTextView >> stashedTexts [

	^ stashedTexts
]
