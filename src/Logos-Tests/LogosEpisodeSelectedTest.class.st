"
I test the LogosEpisodeSelected announcement from the outside: it subclasses PulsarAnnouncement and carries the episode and its book.
"
Class {
	#name : 'LogosEpisodeSelectedTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests-View',
	#package : 'Logos-Tests',
	#tag : 'View'
}

{ #category : 'tests' }
LogosEpisodeSelectedTest >> testCarriesEpisodeAndBook [

	| announcedEpisode announcement announcementBook |
	announcedEpisode := LogosEpisode titled: 'Fundación de Wutan'.
	announcementBook := LogosBook titled: 'Mi libro'.
	announcement := LogosEpisodeSelected on: announcedEpisode book: announcementBook.
	self assert: announcement episode == announcedEpisode.
	self assert: announcement book == announcementBook

]

{ #category : 'tests' }
LogosEpisodeSelectedTest >> testIsAPulsarAnnouncement [

	self assert: LogosEpisodeSelected superclass equals: PulsarAnnouncement

]

{ #category : 'tests' }
LogosEpisodeSelectedTest >> testOnWithoutBookKeepsCompatibility [

	| announcedEpisode announcement |
	announcedEpisode := LogosEpisode titled: 'Fundación de Wutan'.
	announcement := LogosEpisodeSelected on: announcedEpisode.
	self assert: announcement episode == announcedEpisode.
	self assert: announcement book isNil

]
