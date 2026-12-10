"
I am the panelized editor view of the Logos browser: I edit the markdown text of the selected chapter. I listen to LogosChapterSelected to load the chapter, save on the Ctrl+S internal shortcut, on the explicit submit and on the panel save request.
"
Class {
	#name : 'LogosEditorView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'editorPresenter',
		'book'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosEditorView class >> defaultPanelPosition [

	^ SpPanelPosition centerArea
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
	editorPresenter whenSubmitDo: [ :aString | self saveFrom: aString ]

]

{ #category : 'accessing' }
LogosEditorView >> editorPresenter [

	^ editorPresenter
]

{ #category : 'events' }
LogosEditorView >> eventChapterSelected: aLogosChapterSelected [

	book := aLogosChapterSelected book.
	self model: (aLogosChapterSelected chapter)

]

{ #category : 'events' }
LogosEditorView >> eventCharacterSelected: aLogosCharacterSelected [

	book := aLogosCharacterSelected book.
	self model: (aLogosCharacterSelected character)

]

{ #category : 'events' }
LogosEditorView >> eventEpisodeSelected: aLogosEpisodeSelected [

	book := aLogosEpisodeSelected book.
	self model: (aLogosEpisodeSelected episode)

]

{ #category : 'initialization' }
LogosEditorView >> initializePanelWidget: aPanelWidgetPresenter [

	super initializePanelWidget: aPanelWidgetPresenter.
	aPanelWidgetPresenter whenSaveDo: [ :ann | ann success: (self saveFrom: editorPresenter text) ]

]

{ #category : 'initialization' }
LogosEditorView >> initializePresenters [

	super initializePresenters.
	editorPresenter := self instantiate: SeEditorPresenter.
	editorPresenter addStyle: 'editor'.
	editorPresenter language: 'markdown'.
	self layout: (SpBoxLayout newTopToBottom
			 add: editorPresenter expand: true;
			 yourself)
]

{ #category : 'private' }
LogosEditorView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle
]

{ #category : 'private' }
LogosEditorView >> refreshTitle [

	model isNil ifTrue: [ ^ self ].
	self withPanelWidgetDo: [ :panel | panel title: model displayName ]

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

{ #category : 'actions' }
LogosEditorView >> saveFrom: aString [
	"Update the markdown document of the loaded entity (chapter text, character biography or episode narration) and persist it through the book when the book has a root folder; answer whether something was saved."

	model isNil
		ifTrue: [ ^ false ].
	model markdownContent: aString.
	(book notNil and: [ book rootFolder notNil ])
		ifTrue: [ model persistUsing: book ].
	^ true

]

{ #category : 'updating' }
LogosEditorView >> updatePresenter [

	                                                                                     super updatePresenter.
	                                                                                     model isNil ifTrue: [ ^ self ].
	                                                                                     editorPresenter text:
		                                                                                     (model markdownContent
			                                                                                      ifNil: [ '' ]
			                                                                                      ifNotNil: [ model markdownContent ]).
	                                                                                     self refreshTitle
]
