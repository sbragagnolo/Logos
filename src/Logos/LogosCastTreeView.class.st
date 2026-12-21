"
Tree of the characters and the episodes of a book, grouped in sections. The host panel supplies the roots; activating a character or an episode announces LogosCharacterSelected or LogosEpisodeSelected on the view announcer.
"
Class {
	#name : 'LogosCastTreeView',
	#superclass : 'SpPresenter',
	#instVars : [
		'treePresenter',
		'book'
	],
	#category : 'Logos-View',
	#package : 'Logos',
	#tag : 'View'
}

{ #category : 'accessing' }
LogosCastTreeView >> book: aLogosBook [

	book := aLogosBook
]

{ #category : 'initialization' }
LogosCastTreeView >> initializePresenters [
	"Instantiate the cast tree and announce the character or the episode selected in it."

	treePresenter := self newEasyTreeListView
		                 addStyle: 'stTree';
		                 roots: #(  );
		                 children: [ :eachItem | eachItem treeChildren ];
		                 display: [ :eachItem | eachItem displayName ];
		                 whenSelectedItemChangedDo: [ :eachItem | eachItem ifNotNil: [ eachItem activateOn: self ] ];
		                 yourself.
	self layout: (SpBoxLayout newTopToBottom
			 add: treePresenter expand: true;
			 yourself)
]

{ #category : 'announcing' }
LogosCastTreeView >> notifyCharacterSelection: aLogosCharacter [
	"Announce the selected character together with its book on the view announcer."

	self announcer announce: (LogosCharacterSelected on: aLogosCharacter book: book)
]

{ #category : 'announcing' }
LogosCastTreeView >> notifyEpisodeSelection: aLogosEpisode [
	"Announce the selected episode together with its book on the view announcer."

	self announcer announce: (LogosEpisodeSelected on: aLogosEpisode book: book)
]

{ #category : 'updating' }
LogosCastTreeView >> showRoots: aCollection [
	"Replace the roots of the cast tree (the sections)."

	treePresenter roots: aCollection
]

{ #category : 'accessing' }
LogosCastTreeView >> treePresenter [

	^ treePresenter
]
