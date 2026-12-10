"
I test applying agent proposals on a book: creating characters with fields and markdown additions, updating known entities, resolving participants by name and ignoring unknown names.
"
Class {
	#name : 'LogosAgentProposalTest',
	#superclass : 'TestCase',
	#instVars : [
		'book'
	],
	#category : 'Logos-Tests-Agent',
	#package : 'Logos-Tests',
	#tag : 'Agent'
}

{ #category : 'running' }
LogosAgentProposalTest >> setUp [

	super setUp.
	book := LogosBook newWutan

]

{ #category : 'tests' }
LogosAgentProposalTest >> testCreateCharacterAppliesFieldsAndAddition [

	| proposal touched createdCharacter |
	proposal := LogosAgentProposal forDictionary: (Dictionary new
		at: #characterProposals put: { Dictionary new add: 'mode' -> 'create'; add: 'name' -> 'Liu Er'; add: 'fields' -> (Dictionary new add: 'birthDate' -> '1900'; yourself); add: 'contentAddition' -> 'Revelado en el capitulo.'; yourself };
		at: #episodeProposals put: #( ); yourself).
	touched := proposal applyOn: book.
	createdCharacter := book characters detect: [ :each | each name = 'Liu Er' ] ifNone: [ nil ].
	self assert: (createdCharacter notNil) description: 'the proposed character was not created'.
	self assert: (createdCharacter birthDate = '1900') description: 'the birthDate field was not applied'.
	self assert: (createdCharacter biography endsWith: 'Revelado en el capitulo.') description: 'the content addition was not appended'.
	self assert: (touched includes: createdCharacter) description: 'the created character was not reported as touched'

]

{ #category : 'tests' }
LogosAgentProposalTest >> testEmptyProposalTouchesNothing [

	| proposal touched |
	proposal := LogosAgentProposal forDictionary: (Dictionary new
		at: #characterProposals put: #(  );
		at: #episodeProposals put: #(  );
		yourself).
	touched := proposal applyOn: book.
	self assert: touched isEmpty

]

{ #category : 'tests' }
LogosAgentProposalTest >> testEpisodeUpdateResolvesParticipantsByName [

	| proposal touched theEpisode |
	proposal := LogosAgentProposal forDictionary: (Dictionary new
		at: #characterProposals put: #( );
		at: #episodeProposals put: { Dictionary new add: 'mode' -> 'update'; add: 'name' -> 'Fundación de Wutan'; add: 'fields' -> (Dictionary new add: 'participants' -> #( 'Li Shuwen' ); yourself); add: 'contentAddition' -> 'Se narra su impacto en la escuela.'; yourself };
		yourself).
	touched := proposal applyOn: book.
	theEpisode := book episodes first.
	self assert: (touched includes: theEpisode) description: 'the episode was not tracked as touched'.
	self assert: (theEpisode participants includes: (book characters first)) description: 'the proposed participant was not resolved and added'.
	self assert: (theEpisode narration endsWith: 'Se narra su impacto en la escuela.') description: 'the content addition was not appended'

]

{ #category : 'tests' }
LogosAgentProposalTest >> testUpdateKnownCharacterAppendsContentAddition [

	| proposal touched theKnownCharacter |
	proposal := LogosAgentProposal forDictionary: (Dictionary new
		at: #characterProposals put: { Dictionary new add: 'mode' -> 'update'; add: 'name' -> 'li shuwen'; add: 'fields' -> (Dictionary new add: 'styles' -> #( 'Baguazhang' ); yourself); add: 'contentAddition' -> 'Se revela su maestro.'; yourself };
		at: #episodeProposals put: #( ); yourself).
	touched := proposal applyOn: book.
	theKnownCharacter := book characters first.
	self assert: (touched includes: theKnownCharacter) description: 'the known character was not tracked as touched'.
	self assert: (theKnownCharacter styles includes: 'Baguazhang') description: 'the proposed style was not added'.
	self assert: (theKnownCharacter biography endsWith: 'Se revela su maestro.') description: 'the content addition was not appended'

]

{ #category : 'tests' }
LogosAgentProposalTest >> testUpdateUnknownCharacterDoesNothing [

	| proposal touched |
	proposal := LogosAgentProposal forDictionary: (Dictionary new
		at: #characterProposals put: { (Dictionary new
			at: 'mode' put: 'update';
			at: 'name' put: 'Fantasma Inexistente';
			at: 'fields' put: (Dictionary new at: 'birthDate' put: '' yourself);
			yourself) };
		at: #episodeProposals put: #(  );
		yourself).
	touched := proposal applyOn: book.
	self assert: touched isEmpty

]
