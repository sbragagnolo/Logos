"
Markdown text panel. It listens to the entity selection announcements, keeps the loaded entity and its book, delegates the editor and the stashing to a LogosTextView and announces the saved documents.
"
Class {
	#name : 'LogosEditorView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'textView',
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

{ #category : 'connecting' }
LogosEditorView >> connectPresenters [
	"Wire the editor submit and text changes of the text view and the saved documents announcements."

	super connectPresenters.
	self textEditor whenSubmitDo: [ :aString | self saveFrom: aString ].
	self textEditor whenTextChangedDo: [ self refreshTitle ].
	textView announcer when: LogosDocumentSaved send: #savedDocumentFromTextView: to: self
]

{ #category : 'saving' }
LogosEditorView >> detachFromDocument [
	"Unload the current entity, clear the text view and forget the stashes (used when the browser adopts another book)."

	model := nil.
	self textView reset.
	self refreshTitle
]

{ #category : 'accessing' }
LogosEditorView >> editorPresenter [

	^ self textEditor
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
	"Wire the panel save shortcut to the persistence of the text view content."

	super initializePanelWidget: aPanelWidgetPresenter.
	aPanelWidgetPresenter whenSaveDo: [ :ann | ann success: (self saveFrom: self editorPresenter text) ]
]

{ #category : 'initialization' }
LogosEditorView >> initializePresenters [
	"Compose the text view."

	super initializePresenters.
	textView := self instantiate: LogosTextView.
	self layout: (SpBoxLayout newTopToBottom
			 add: textView expand: true;
			 yourself)
]

{ #category : 'monitoring' }
LogosEditorView >> isDirty [
	"Answer whether the loaded entity has unsaved markdown edits (typed in the text view or kept in the stash)."

	^ self textView isDirtyFor: model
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
	"Save the current text view content into the loaded chapter and its folder."

	^ self saveFrom: self editorPresenter text
]

{ #category : 'saving' }
LogosEditorView >> saveFrom: aString [
	"Update the markdown document of the loaded entity, flush it to disk through its book and re-announce the saved document; the text view does the persistence work. Answer whether the save happened."

	^ self textView saveText: aString for: model book: book
]

{ #category : 'saving' }
LogosEditorView >> savedDocumentFromTextView: anAnnouncement [
	"Inform the saved location and re-announce the saved document so the browser can react."

	anAnnouncement book notNil ifTrue: [
			self notificationCenter ifNotNil: [ :eachCenter |
					[ eachCenter inform: 'Saved under ' , anAnnouncement book rootFolder pathString ]
						on: Deprecation
						do: [ nil ] ] ].
	self refreshTitle.
	self announcer announce: anAnnouncement
]

{ #category : 'stashing' }
LogosEditorView >> stashCurrentText [
	"Ask the text view to keep the unsaved text of the loaded entity before switching."

	^ self textView stashCurrentTextFor: model
]

{ #category : 'accessing' }
LogosEditorView >> stashedTexts [

	^ self textView stashedTexts
]

{ #category : 'private' }
LogosEditorView >> textEditor [
	"Answer the markdown editor owned by the text view."

	^ textView editorPresenter
]

{ #category : 'accessing' }
LogosEditorView >> textView [

	^ textView
]

{ #category : 'updating' }
LogosEditorView >> updatePresenter [

	super updatePresenter.
	model ifNil: [ ^ self ].
	self textView refreshContentFor: model.
	self refreshTitle
]
