"
I am the panelized editor view of the Logos browser: I edit the markdown text of the selected chapter. I listen to LogosChapterSelected to load the chapter, save on the Ctrl+S internal shortcut, on the explicit submit and on the panel save request.
"
Class {
	#name : 'LogosEditorView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'editorPresenter',
		'book',
		'stashedTexts'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosEditorView class >> defaultPanelPosition [

	^ SpPanelPosition centerArea
]

{ #category : 'defaults' }
LogosEditorView class >> mustStayOpen [
	"The reviewer decided the markdown editor panel must not be closable."

	^ true

]

{ #category : 'accessing' }
LogosEditorView >> book [
	"Answer the book owning the loaded chapter, remembered from the last selection announcement so saves can reach the persistence layer."

	^ book

]

{ #category : 'accessing' }
LogosEditorView >> book: aLogosBook [
	book := aLogosBook

]

{ #category : 'initialization' }
LogosEditorView >> connectPresenters [

	super connectPresenters.
	editorPresenter whenSubmitDo: [ :aString | self saveFrom: aString ].
	editorPresenter whenTextChangedDo: [ self refreshTitle ]

]

{ #category : 'saving' }
LogosEditorView >> detachFromDocument [
	"Unload the current entity, clear the editor and forget the stashes (used when the browser adopts another book)."
	model := nil.
	stashedTexts := IdentityDictionary new.
	editorPresenter text: ''. 
	self refreshTitle
]

{ #category : 'accessing' }
LogosEditorView >> editorPresenter [

	^ editorPresenter
]

{ #category : 'events' }
LogosEditorView >> eventChapterSelected: aLogosChapterSelected [

	self stashCurrentText.
	book := aLogosChapterSelected book.
	self model: aLogosChapterSelected chapter

]

{ #category : 'events' }
LogosEditorView >> eventCharacterSelected: aLogosCharacterSelected [

	self stashCurrentText.
	book := aLogosCharacterSelected book.
	self model: aLogosCharacterSelected character

]

{ #category : 'events' }
LogosEditorView >> eventEpisodeSelected: aLogosEpisodeSelected [

	self stashCurrentText.
	book := aLogosEpisodeSelected book.
	self model: aLogosEpisodeSelected episode

]

{ #category : 'initialization' }
LogosEditorView >> initializePanelWidget: aPanelWidgetPresenter [

	super initializePanelWidget: aPanelWidgetPresenter.
	aPanelWidgetPresenter whenSaveDo: [ :ann | ann success: (self saveFrom: editorPresenter text) ]

]

{ #category : 'initialization' }
LogosEditorView >> initializePresenters [

	super initializePresenters.
	stashedTexts := IdentityDictionary new.
	editorPresenter := self instantiate: SeEditorPresenter.
	editorPresenter addStyle: 'editor'.
	editorPresenter language: 'markdown'.
	self layout: (SpBoxLayout newTopToBottom
		add: editorPresenter expand: true;
		yourself)

]

{ #category : 'monitoring' }
LogosEditorView >> isDirty [
	"Answer whether the loaded entity has unsaved markdown edits (typed here or kept in the stash)."

	model ifNil: [ ^ false ].
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	(stashedTexts at: model ifAbsent: [ nil ])
		ifNil: [ ^ editorPresenter text ~= (model markdownContent ifNil: [ '' ]) ]
		ifNotNil: [ ^ true ]

]

{ #category : 'private' }
LogosEditorView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self pinned: self class mustStayOpen

]

{ #category : 'private' }
LogosEditorView >> refreshTitle [

	model isNil
		ifTrue: [ ^ self ].
	self withPanelWidgetDo: [ :panel |
		self isDirty
			ifTrue: [ panel title: '• ' , (model displayName) ]
			ifFalse: [ panel title: (model displayName) ] ]

]

{ #category : 'events' }
LogosEditorView >> registerToEvents [

	super registerToEvents.
	self announcer when: LogosChapterSelected send: #eventChapterSelected: to: self.
	self announcer when: LogosCharacterSelected send: #eventCharacterSelected: to: self.
	self announcer when: LogosEpisodeSelected send: #eventEpisodeSelected: to: self.
	self notificationCenter when: LogosChapterSelected send: #eventChapterSelected: to: self.
	self notificationCenter when: LogosCharacterSelected send: #eventCharacterSelected: to: self.
	self notificationCenter when: LogosEpisodeSelected send: #eventEpisodeSelected: to: self

]

{ #category : 'actions' }
LogosEditorView >> saveChapter [
	"Save the current editor text into the loaded chapter and its folder."

	^ self saveFrom: editorPresenter text

]

{ #category : 'saving' }
LogosEditorView >> saveFrom: aString [
	"Update the markdown document of the loaded entity, flush it to disk (an in-memory book first takes its default folder), and announce the saved document so the browser can react. The model never learns about agents."

	| oldContent savedEntity |
	model ifNil: [ ^ false ].
	oldContent := model markdownContent ifNil: [ '' ].
	model markdownContent: aString.
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	stashedTexts removeKey: model ifAbsent: [ nil ].
	book notNil
		ifTrue: [
			book ensureRootFolder.
			model persistUsing: book.
			self notificationCenter ifNotNil: [ :eachCenter | [ eachCenter inform: 'Saved under ' , book rootFolder pathString ] on: Deprecation do: [ nil ] ] ].
	self refreshTitle.
	savedEntity := model.
	self announcer announce: (LogosDocumentSaved on: savedEntity book: book oldContent: oldContent newContent: aString).
	^ true
]

{ #category : 'stashing' }
LogosEditorView >> stashCurrentText [
	"Keep the current editor text for the loaded entity when it differs from the stored markdown, so switching elements does not lose unsaved edits."

	| currentText |
	model ifNil: [ ^ self ].
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	currentText := editorPresenter text.
	currentText = (model markdownContent ifNil: [ '' ])
		ifTrue: [ stashedTexts removeKey: model ifAbsent: [ nil ] ]
		ifFalse: [ stashedTexts at: model put: currentText ]

]

{ #category : 'accessing' }
LogosEditorView >> stashedTexts [

	^ stashedTexts

]

{ #category : 'updating' }
LogosEditorView >> updatePresenter [

	super updatePresenter.
	model isNil
		ifTrue: [ ^ self ].
	stashedTexts ifNil: [ stashedTexts := IdentityDictionary new ].
	(stashedTexts at: model ifAbsent: [ nil ])
		ifNil: [ editorPresenter text: (model markdownContent ifNil: [ '' ]) ]
		ifNotNil: [ editorPresenter text: (stashedTexts at: model ifAbsent: [ nil ]) ].
	self refreshTitle

]
