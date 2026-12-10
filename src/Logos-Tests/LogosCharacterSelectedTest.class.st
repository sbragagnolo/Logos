"
I test the LogosCharacterSelected announcement from the outside: it subclasses PulsarAnnouncement and carries the character and its book.
"
Class {
	#name : 'LogosCharacterSelectedTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'tests' }
LogosCharacterSelectedTest >> testCarriesCharacterAndBook [

	| announcedCharacter announcement announcementBook |
	announcedCharacter := LogosCharacter named: 'Li Shuwen'.
	announcementBook := LogosBook titled: 'Mi libro'.
	announcement := LogosCharacterSelected on: announcedCharacter book: announcementBook.
	self assert: announcement character == announcedCharacter.
	self assert: announcement book == announcementBook

]

{ #category : 'tests' }
LogosCharacterSelectedTest >> testIsAPulsarAnnouncement [

	self assert: LogosCharacterSelected superclass equals: PulsarAnnouncement

]

{ #category : 'tests' }
LogosCharacterSelectedTest >> testOnWithoutBookKeepsCompatibility [

	| announcedCharacter announcement |
	announcedCharacter := LogosCharacter named: 'Liu Yunqiao'.
	announcement := LogosCharacterSelected on: announcedCharacter.
	self assert: announcement character == announcedCharacter.
	self assert: announcement book isNil

]
