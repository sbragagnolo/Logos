"
I test the LogosCastView without any real UI: the cast sections fed by the book, the activation announcements for characters and episodes, the silent activation of sections and the displayName contract.
"
Class {
	#name : 'LogosCastViewTest',
	#superclass : 'TestCase',
	#instVars : [
		'view',
		'book',
		'received'
	],
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'private' }
LogosCastViewTest >> recordAnnouncement: anAnnouncement [

	received add: anAnnouncement

]

{ #category : 'running' }
LogosCastViewTest >> setUp [

	super setUp.
	book := LogosBook newWutan

]

{ #category : 'tests' }
LogosCastViewTest >> testActivatingCharacterAnnouncesCharacterSelected [

	| activatedCharacter |
	received := OrderedCollection new.
	activatedCharacter := book characters first.
	view := LogosCastView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	view notificationCenter: Announcer new.
	view notificationCenter when: LogosCharacterSelected send: #recordAnnouncement: to: self.
	activatedCharacter activateOn: view.
	self
		assert: received size equals: 1;
		assert: received first class equals: LogosCharacterSelected;
		assert: received first character == activatedCharacter;
		assert: received first book == book

]

{ #category : 'tests' }
LogosCastViewTest >> testActivatingEpisodeAnnouncesEpisodeSelected [

	| activatedEpisode |
	received := OrderedCollection new.
	activatedEpisode := book episodes first.
	view := LogosCastView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	view notificationCenter: Announcer new.
	view notificationCenter when: LogosEpisodeSelected send: #recordAnnouncement: to: self.
	activatedEpisode activateOn: view.
	self
		assert: received size equals: 1;
		assert: received first class equals: LogosEpisodeSelected;
		assert: received first episode == activatedEpisode;
		assert: received first book == book

]

{ #category : 'tests' }
LogosCastViewTest >> testActivatingSectionDoesNotAnnounce [

	received := OrderedCollection new.
	view := LogosCastView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	view notificationCenter: Announcer new.
	view notificationCenter when: LogosCharacterSelected send: #recordAnnouncement: to: self.
	view notificationCenter when: LogosEpisodeSelected send: #recordAnnouncement: to: self.
	view treeRoots first activateOn: view.
	self assert: received isEmpty

]

{ #category : 'tests' }
LogosCastViewTest >> testDisplayNamesFollowTheTreeContract [

	self
		assert: (LogosCharacter named: 'Li Shuwen') displayName
		equals: 'Li Shuwen'.
	self
		assert: (LogosEpisode titled: 'Un evento') displayName
		equals: 'Un evento'

]

{ #category : 'tests' }
LogosCastViewTest >> testEpisodiosSectionExposesBookEpisodes [

	view := LogosCastView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	self
		assert: (view treeRoots last treeChildren asArray)
		equals: (book episodes asArray)

]

{ #category : 'tests' }
LogosCastViewTest >> testLayoutIsASpecLayout [

	view := LogosCastView basicNew.
	view initialize.
	self assert: (view layout isKindOf: SpExecutableLayout)

]

{ #category : 'tests' }
LogosCastViewTest >> testPersonajesSectionExposesBookCharacters [

	view := LogosCastView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	self
		assert: (view treeRoots first treeChildren asArray)
		equals: (book characters asArray)

]

{ #category : 'tests' }
LogosCastViewTest >> testTreeRootsAreEmptyWithoutModel [

	view := LogosCastView basicNew.
	view initialize.
	self assert: view treeRoots isEmpty

]

{ #category : 'tests' }
LogosCastViewTest >> testTreeRootsAreTwoCastSectionsWithModel [

	view := LogosCastView basicNew.
	view setModelBeforeInitialization: book.
	view initialize.
	self assert: (view treeRoots size) equals: 2.
	self assert: (view treeRoots first title) equals: 'Personajes'.
	self assert: (view treeRoots last title) equals: 'Episodios'

]
