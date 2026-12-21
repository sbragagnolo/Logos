"
Cast panel of the book. It composes the cast tree (characters and episodes sections) and announces the selection of a character or an episode through the shared notification center.
"
Class {
	#name : 'LogosCastView',
	#superclass : 'PulsarBaseView',
	#instVars : [
		'castTreeView'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'defaults' }
LogosCastView class >> defaultPanelPosition [

	^ SpPanelPosition startArea
		row: 2;
		yourself

]

{ #category : 'private' }
LogosCastView >> castSections [

	^ Array
		  with: (LogosCastSection titled: 'Characters' entities: model characters)
		  with: (LogosCastSection titled: 'Episodes' entities: model episodes)
]

{ #category : 'accessing' }
LogosCastView >> castTreeView [

	^ castTreeView
]

{ #category : 'connecting' }
LogosCastView >> connectPresenters [

	super connectPresenters.
	castTreeView announcer when: LogosCharacterSelected send: #forwardCharacterSelection: to: self.
	castTreeView announcer when: LogosEpisodeSelected send: #forwardEpisodeSelection: to: self
]

{ #category : 'private' }
LogosCastView >> forwardCharacterSelection: anAnnouncement [
	"Re-announce the character selected in the tree through the notification center."

	self notifyCharacterSelection: anAnnouncement character
]

{ #category : 'private' }
LogosCastView >> forwardEpisodeSelection: anAnnouncement [
	"Re-announce the episode selected in the tree through the notification center."

	self notifyEpisodeSelection: anAnnouncement episode
]

{ #category : 'initialization' }
LogosCastView >> initializePresenters [
	"Compose the cast tree."

	super initializePresenters.
	self addStyle: 'logosCastView'.
	castTreeView := self instantiate: LogosCastTreeView.
	castTreeView book: self model.
	castTreeView showRoots: self treeRoots.
	self layout: (SpBoxLayout newTopToBottom
			 add: castTreeView expand: true;
			 yourself)
]

{ #category : 'announcing' }
LogosCastView >> notifyCharacterSelection: aLogosCharacter [
	"Announce the selected character together with its book, so the sheet view can load and edit it."

	self notificationCenter announce: (LogosCharacterSelected on: aLogosCharacter book: self model)

]

{ #category : 'announcing' }
LogosCastView >> notifyEpisodeSelection: aLogosEpisode [
	"Announce the selected episode together with its book, so the sheet view can load and edit it."

	self notificationCenter announce: (LogosEpisodeSelected on: aLogosEpisode book: self model)

]

{ #category : 'private' }
LogosCastView >> panelPlaced: aPanelWidgetPresenter [

	super panelPlaced: aPanelWidgetPresenter.
	self refreshTitle

]

{ #category : 'private' }
LogosCastView >> refreshTitle [

	self withPanelWidgetDo: [ :panel | panel title: 'Characters and episodes' ]
]

{ #category : 'private' }
LogosCastView >> treeRoots [

	^ model isNil
		ifTrue: [ #(  ) ]
		ifFalse: [ self castSections ]

]

{ #category : 'updating' }
LogosCastView >> updatePresenter [

	super updatePresenter.
	castTreeView book: self model.
	castTreeView showRoots: self treeRoots
]
