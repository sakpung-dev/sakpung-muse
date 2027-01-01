#Requires -Version 5.1
<#
.SYNOPSIS
Update an existing Windows SAKPUNG Muse installation to v0.3.7.
.DESCRIPTION
Stop the server, keep its launch options, then run this file in the runtime
folder, or specify -InstallDir. No elevation, GPU allocation, process changes,
model downloads or settings changes. Online updates use the matching Windows
runtime archive. Its files are checked against SHA-256 digests pinned in this script.
For offline operation extract the update ZIP and run its copy of this script.
.EXAMPLE
.\Update-Muse.ps1 -PlanOnly
.EXAMPLE
.\Update-Muse.ps1 -InstallDir C:\Muse
.EXAMPLE
.\Update-Muse.ps1 -InstallDir C:\Muse -Rollback
#>
[CmdletBinding()]
param(
    [string] $InstallDir,
    [switch] $PlanOnly,
    [switch] $Rollback
)
$ErrorActionPreference = 'Stop'
$release = 'v0.3.7'
$build = '20270102.23'
$sourceBase = 'https://github.com/sakpung-dev/sakpung-muse/releases/download/v0.3.7'
$bridge = 'sakpung_muse_http_server.py'
$exe = 'sakpung_muse_server.exe'
# Keys are the official worker hashes. Each profile permits only exact file names
# and known old hashes. Unknown files and custom launchers are never replaced.
$builds = @{
    '1717d77a4d72cdd8ff7afc20f0a7809d54675b0b1bab7ce344d79970bfabac77' = @{
        Arch='sm120a'; Pairs=@{'1717d77a4d72cdd8ff7afc20f0a7809d54675b0b1bab7ce344d79970bfabac77'='f239a8dcc4258bedbd8dd80f01f63196a0b3891edee44dce54984025f897260f'; '83ed84b95e958e3309514cce776b7143657d87fb93355ce2e8dae83c0fd6ba7f'='25a621d36962486837e6098fbde8a6933ab7d3c36afb135851d43607b6395ae9'; '444b8293f8bc598e4fc135d8c617298f845fcc4f5780979bbfb6b13367d04ec5'='e574a6e3e3d932abca46bd732d864d03b2a8da116aaf67f5b0450d92df93f7eb'; '1eab39e3693ec233c8ba6341f8cfb65ab04322681794f52ff1b26f94b03642c8'='cd965b0f66305babd0d3ca7a06e5421e7ab58e1ded19ceb7394b69b1ae2074f8'}; Files=@{
            'Ask-Muse.ps1' = @{Entry='sm120a/Ask-Muse.ps1'; Hash='7339136ad1c64bc9463119112b1262813798ffe307b669533c28a4daeb1561f8'; From=@('-','7339136ad1c64bc9463119112b1262813798ffe307b669533c28a4daeb1561f8')}
            'NOTICE' = @{Entry='shared/NOTICE'; Hash='217cbad7e2e76ce57e68f94f471851103407951b9f229877f0073bedcad15f99'; From=@('a35218cdddbb0391e6c81b8ada09821173676036d18edc399a972dfec705e15c')}
            'WEB_SEARCH.md' = @{Entry='shared/WEB_SEARCH.md'; Hash='5d7409851d7223caeb6679c33840b18156241c77554e2e966eec98109ea87772'; From=@('-','020060a6417ba80697260c9a4787ae25f482e006ce8aaf1ab738a1355922fbac','03e3d7aeb463298fe049c54acab64be19e849dbfd897a0ae410a4e522854fbcc','1133f70c7908241e994d347b2e1a6336f95cdd2ed840d9400fe68509f3324c49','3914c0b6f0e792ad72a66ea69396faabe3914b6eb20ba14b07e88dd106744b57','5f39953e3a19d67077ac299845063caf40004f4c60c5ffc4f115a735867090d1','6db8631425501aecdad55d38609c6383d152ade72caca96124c7efb8b8e17611','b1b8f41ea8a5547df018aacc0943c8a77fbdc8e00f65ec2e8e309d744c41753c','ee84d8aa12bb583ef8fe87028b7391a87c4105a01113934f2dc5d04249166dbf')}
            'sakpung_muse_http_server.py' = @{Entry='shared/sakpung_muse_http_server.py'; Hash='a2caf0cec3025952e3fd37142fa8e833c1010054c3770114e4339374b06d98b2'; From=@('039b50f35c85f7000e5c09b6ae446e938f70e8ae7793751e61b2b36c3f4ce5c3','4e3cec8e0a5cb46e236eca35d7a7f60bacac1028e39a9bb1099b3fc2707ba985','5999deff12e544ae3bb8eee276a8af7ae30ba2321a3421ea57e2d2a4023e30b6','623fcda78fc967e11e91bd8d3db33d33208539c61943d1531e3f494e6749af47','821ea9ad9a2590b1fc9c2a656d929aecfd437bd1a5907f0524b4cdac59ee39e5','8ea03c8bc49ea146da4c4f3ef611a5249244678263c265cb21eff0d0d06fe0dd','c218793bb642fc089031f7a2f4b65ecdb6fcf8c31f6d0b7f7ebc74cd6a8ac326','c450eb73dc73424b2b0d39ab71678acf286781289ebb4f11e0f7f50f1edd7b96','f2ce61e03583623f8dcecd1b7e7fe013d1f3edb464efd243f47de7077e61fdb4')}
            'sakpung_muse_server.exe' = @{Entry='sm120a/sakpung_muse_server.exe'; Hash='1eab39e3693ec233c8ba6341f8cfb65ab04322681794f52ff1b26f94b03642c8'; From=@('1717d77a4d72cdd8ff7afc20f0a7809d54675b0b1bab7ce344d79970bfabac77','444b8293f8bc598e4fc135d8c617298f845fcc4f5780979bbfb6b13367d04ec5','83ed84b95e958e3309514cce776b7143657d87fb93355ce2e8dae83c0fd6ba7f')}
            'sakpung_muse_server_dma.exe' = @{Entry='sm120a/sakpung_muse_server_dma.exe'; Hash='cd965b0f66305babd0d3ca7a06e5421e7ab58e1ded19ceb7394b69b1ae2074f8'; From=@('25a621d36962486837e6098fbde8a6933ab7d3c36afb135851d43607b6395ae9','e574a6e3e3d932abca46bd732d864d03b2a8da116aaf67f5b0450d92df93f7eb','f239a8dcc4258bedbd8dd80f01f63196a0b3891edee44dce54984025f897260f')}
            'smoke_muse.py' = @{Entry='shared/smoke_muse.py'; Hash='82b0fb811e067432cdf5da5d4d8ad3f4d2e24878977270208809018a162ea1a4'; From=@('-','3376ba93413347aabe335403aed5124fcf5c813e6e8a02cd3f83747b2a2a7c36','456c0e45b0071c8f4c348cb641b0adf8708a63d2912b78dc55a0b9b7c66b0cfb','672c09c243dbd34ff097bb463ee42d468ba1fd42ab84a7a641e4ae90a3a1ff07','916ba57bf25edf8bfa9a3d017e09505f1087311f19f44843a0e303c18af0bd6d','afd9858ff1f785c6b54a682c8f7a8beb7cf1bd5833763c8aad4a522652dae5b1','c829ba95d7791da3b3d5d7912f6e4d964ed567efe5f7ffc560c38e4968386add','f67448d58303828404d474a2600d648408abed92ac2309cc5570e0d83a0fff56')}
            'start_12gb_c1.ps1' = @{Entry='sm120a/start_12gb_c1.ps1'; Hash='5efb4331635c40f65a3f929cb4bd05bac3012e95115a495de1f547f1a8c3dd1d'; From=@('0c83e0d3b69ade9812195a5d60a7749345e5840f0e78132ff7efc1d1188f7382','395195e62b61cf1965adbcabefffef2abd4aa4f7a75c2622bfcdc107e621ccd0','59ae893f5745c4701b47435a2eda109d87c28d404f027770ff076c02b73a7e04','8f368d0af70412a276de8705b8a86083d2bb958fd6b88db64b044c27b7c5882a','94e9e215baa3136aa70df8cfc73d46aa29efdcb47e397b9cda8eb12303c2597d','c6bd0dcaecb71b93284ef9da9eea3e0c74611dbd880ed54daaa9e6e35fc3c2f3')}
            'start_16gb_c1.ps1' = @{Entry='sm120a/start_16gb_c1.ps1'; Hash='03e886594b580bb9bd5311b89855d3f9fa50aa3cee2521f8b86e57edffdd4f0c'; From=@('144f65e9f713f523a9a1520f97d95f6b7e4ff739f76b8357702269f69ab88051','168178f0494e7b2cb50bb7de0d5e2b95fa3ab0d012134b3848049e1ea7464f37','660e3306e9cf1988f3fff5a01cf3cf5d31d8263bacbd2afd0b59fc0329d2c047','69b19171d004911457a24a8cb0bb494ef861e15bdff64e34d5aa252b00f6df09','c3f16ded6e44578477ec25c1218cb56d668c548c46c137eeb4915372f8ccd8f1','fae73f5830c1671bc0886b3aa4ad4071517c8f0873c5694397ea20e05e89fc70')}
            'start_5090.ps1' = @{Entry='sm120a/start_5090.ps1'; Hash='d33b1049becc5f49903bbe6b899c76b65052b688375f9444d0d04f84c1db0ad6'; From=@('5c3e490764d331d90484166cef51196b2e21e4114f8e142f5e7ad44bcf559295','8dd19e5d6f9b3879811d9e705f0a10dbe1a9288f45704fc2e2f5e0ba8c1b7fc8','a78df60793110b072bb1aef106638e10990ca0147ec15f686b0acbae785ca33b','d364907cdd922520d90799977596df79d1cfe398843e9711cda70c58e62e1f88','efd20aaedecca78a7a4b3c38befaa01eb5cc9a9082e59f54a834a9184de7d1db','fc1ce351edb0f5956be18c1aca59f0243bc7a580bb723a16ee140ea5fb9276b0')}
            'test_search.py' = @{Entry='shared/test_search.py'; Hash='3307bc4063636414c79178f243b6c80c7681d244fb4778d5a5912a59f9596725'; From=@('-','24d37bfdef2abdf914653b92d2637a452c33b83220a9ca44d68c1acafa7b8742')}
            'test_tool_loop.py' = @{Entry='shared/test_tool_loop.py'; Hash='abb79582606a9dd4346ede89bd48a45370eee8b0c1dfd5048d166a899b232e5a'; From=@('-','027f88c4b4cb64aa60d10148ee9757ce9dd4c6a2cd5cf1e92008461742c225c5','138b19b35414d11ad5d866518a4d6aa63b0e252f1b6d734eb9567fd59584e7ee','53f14e282810942b505afef9c2e81b387f3d5325e6283907e5436aa3f15019ad','5f82de191041dd2484001ab1cbd7729c6bb55257a0b3b1f98dd1670db81e8a70','e121950e9b37fd15bedb861dcf87057e5f815f0d8d9b883ae820ecccf51a73f7','f335364315c33422c1a212fd4c4fdc28a2a3776c52082d923fb7bb19fb09e314')}
        }
    }
    '069ccce78819a125acfc10ecaf3fc3582ef05c8784bd26e124c4d9506d679ac6' = @{
        Arch='sm89'; Pairs=@{'069ccce78819a125acfc10ecaf3fc3582ef05c8784bd26e124c4d9506d679ac6'='05c182d826784875a57f18ac75aeadb324498fac5efedf5fb0ab3957b59680a2'; 'a1ba15d28ddf8c63dbc5c5eaac45b565ea0ba6e0b7410d2e18ccc33514fd9d11'='636b97fcaf5ad25a395822bac1119424d7523476244a7c960d4fa8b0383f108b'; '53b48f2e46bf118b4fc5c8bcf8ca8585d9f48ab1069e3426f737738087a64045'='f2a4b367c9568fdc6ebe44bb24b5ee6a52c29d472e4e5d2ed974c7a6f409d696'; 'b4b2cbfe8dd5c7e41577e2fa0a70342873efac31ada6c642235a21f13d524334'='22bbf67760cd4a2d2a9d15a287e0d9bfeed381d2887b2d9e88b982fb1a97f0d0'}; Files=@{
            'Ask-Muse.ps1' = @{Entry='sm89/Ask-Muse.ps1'; Hash='7339136ad1c64bc9463119112b1262813798ffe307b669533c28a4daeb1561f8'; From=@('-','7339136ad1c64bc9463119112b1262813798ffe307b669533c28a4daeb1561f8')}
            'NOTICE' = @{Entry='shared/NOTICE'; Hash='217cbad7e2e76ce57e68f94f471851103407951b9f229877f0073bedcad15f99'; From=@('a35218cdddbb0391e6c81b8ada09821173676036d18edc399a972dfec705e15c')}
            'WEB_SEARCH.md' = @{Entry='shared/WEB_SEARCH.md'; Hash='5d7409851d7223caeb6679c33840b18156241c77554e2e966eec98109ea87772'; From=@('-','020060a6417ba80697260c9a4787ae25f482e006ce8aaf1ab738a1355922fbac','03e3d7aeb463298fe049c54acab64be19e849dbfd897a0ae410a4e522854fbcc','1133f70c7908241e994d347b2e1a6336f95cdd2ed840d9400fe68509f3324c49','3914c0b6f0e792ad72a66ea69396faabe3914b6eb20ba14b07e88dd106744b57','5f39953e3a19d67077ac299845063caf40004f4c60c5ffc4f115a735867090d1','6db8631425501aecdad55d38609c6383d152ade72caca96124c7efb8b8e17611','b1b8f41ea8a5547df018aacc0943c8a77fbdc8e00f65ec2e8e309d744c41753c','ee84d8aa12bb583ef8fe87028b7391a87c4105a01113934f2dc5d04249166dbf')}
            'sakpung_muse_http_server.py' = @{Entry='shared/sakpung_muse_http_server.py'; Hash='a2caf0cec3025952e3fd37142fa8e833c1010054c3770114e4339374b06d98b2'; From=@('039b50f35c85f7000e5c09b6ae446e938f70e8ae7793751e61b2b36c3f4ce5c3','4e3cec8e0a5cb46e236eca35d7a7f60bacac1028e39a9bb1099b3fc2707ba985','5999deff12e544ae3bb8eee276a8af7ae30ba2321a3421ea57e2d2a4023e30b6','623fcda78fc967e11e91bd8d3db33d33208539c61943d1531e3f494e6749af47','821ea9ad9a2590b1fc9c2a656d929aecfd437bd1a5907f0524b4cdac59ee39e5','8ea03c8bc49ea146da4c4f3ef611a5249244678263c265cb21eff0d0d06fe0dd','c218793bb642fc089031f7a2f4b65ecdb6fcf8c31f6d0b7f7ebc74cd6a8ac326','c450eb73dc73424b2b0d39ab71678acf286781289ebb4f11e0f7f50f1edd7b96','f2ce61e03583623f8dcecd1b7e7fe013d1f3edb464efd243f47de7077e61fdb4')}
            'sakpung_muse_server.exe' = @{Entry='sm89/sakpung_muse_server.exe'; Hash='b4b2cbfe8dd5c7e41577e2fa0a70342873efac31ada6c642235a21f13d524334'; From=@('069ccce78819a125acfc10ecaf3fc3582ef05c8784bd26e124c4d9506d679ac6','53b48f2e46bf118b4fc5c8bcf8ca8585d9f48ab1069e3426f737738087a64045','a1ba15d28ddf8c63dbc5c5eaac45b565ea0ba6e0b7410d2e18ccc33514fd9d11')}
            'sakpung_muse_server_dma.exe' = @{Entry='sm89/sakpung_muse_server_dma.exe'; Hash='22bbf67760cd4a2d2a9d15a287e0d9bfeed381d2887b2d9e88b982fb1a97f0d0'; From=@('05c182d826784875a57f18ac75aeadb324498fac5efedf5fb0ab3957b59680a2','636b97fcaf5ad25a395822bac1119424d7523476244a7c960d4fa8b0383f108b','f2a4b367c9568fdc6ebe44bb24b5ee6a52c29d472e4e5d2ed974c7a6f409d696')}
            'smoke_muse.py' = @{Entry='shared/smoke_muse.py'; Hash='82b0fb811e067432cdf5da5d4d8ad3f4d2e24878977270208809018a162ea1a4'; From=@('-','3376ba93413347aabe335403aed5124fcf5c813e6e8a02cd3f83747b2a2a7c36','456c0e45b0071c8f4c348cb641b0adf8708a63d2912b78dc55a0b9b7c66b0cfb','672c09c243dbd34ff097bb463ee42d468ba1fd42ab84a7a641e4ae90a3a1ff07','916ba57bf25edf8bfa9a3d017e09505f1087311f19f44843a0e303c18af0bd6d','afd9858ff1f785c6b54a682c8f7a8beb7cf1bd5833763c8aad4a522652dae5b1','c829ba95d7791da3b3d5d7912f6e4d964ed567efe5f7ffc560c38e4968386add','f67448d58303828404d474a2600d648408abed92ac2309cc5570e0d83a0fff56')}
            'start_12gb_c1.ps1' = @{Entry='sm89/start_12gb_c1.ps1'; Hash='c23dca66f8b504b25e941a3cf6c38e574a7671eb72c7ca0b26b1dfbfd06adfda'; From=@('02220f166570e89f594dcc4b5e9933927eadcf5df0e6c746d421deefc4aa564e','036eeb73067db37922eac15b9ca89729100cf4a2666249e9f3022299c58e7d92','1f4c635300a45f976d2353770e705bec64a4e6c1c1444e96215e44184a42ad8c','61ce787dbf799bad726cb6b989f234ad1106575be8c9ac6d7402622e75f59ffe','7146602bdcff881a983fe348ebcabb7467b56eac7a5a3b168f2ca3a5d0085e24','fd133d5c2b40979b171d8be61948510a68c924f9c8e206c366c9095c9fdc64ff')}
            'start_16gb_c1.ps1' = @{Entry='sm89/start_16gb_c1.ps1'; Hash='f620d914243b56df09fc9837c539e14ec6bbdccc14c39dabf3b8451e864d1bd5'; From=@('02d7913339c6046d3ee94cb86eb601fe0c310c02851d9f582dac732b7e8be47a','07043774acef36f080058327847df66fb371ec605bf3e194011fe4e2378278ab','075690a533dbb1ea37f184069edd1e4ee1db82a3c96d5540584803742d3af162','320c6a90e66901a1eeabd8333cc020284b8783866d4708568f4095483696daa6','bb9a2413ef802194f37f5ad6c23d591ab407242ce09d0db493ea0da217c4e256','cb9829637f3ab6a10923218a8eec603321ae5a27bd3dcbc8fb5be81bab431283')}
            'start_4090.ps1' = @{Entry='sm89/start_4090.ps1'; Hash='d900c5c1cfdfa1462c76c18486b9f51ddf649475cdf7c85c57ef3fb6b56f6cb0'; From=@('55f650b86a8bed39231a770ee1a826953dfca83e04c507f95f4bbb863935fd6a','89beeb846e4f0aad843a396e8d4c048db0810b0227d0904ed1c185b2ee949e30','b9c5638bacc80c831953179aae550527433127f4bf416fcb374b4f48dd5fbccb','cd25e543ba577d27de16db497c18018eac51b7c71119dc0033dfe9ae336bc772','cec37752ea3fa3dad7f1665a7b5d31216456001566717a964e08ea7079ba39cc','f1ead0e876bfca23fc44eff894a43431207c7e8321ea73cb8e17ab86cc614ae5')}
            'test_search.py' = @{Entry='shared/test_search.py'; Hash='3307bc4063636414c79178f243b6c80c7681d244fb4778d5a5912a59f9596725'; From=@('-','24d37bfdef2abdf914653b92d2637a452c33b83220a9ca44d68c1acafa7b8742')}
            'test_tool_loop.py' = @{Entry='shared/test_tool_loop.py'; Hash='abb79582606a9dd4346ede89bd48a45370eee8b0c1dfd5048d166a899b232e5a'; From=@('-','027f88c4b4cb64aa60d10148ee9757ce9dd4c6a2cd5cf1e92008461742c225c5','138b19b35414d11ad5d866518a4d6aa63b0e252f1b6d734eb9567fd59584e7ee','53f14e282810942b505afef9c2e81b387f3d5325e6283907e5436aa3f15019ad','5f82de191041dd2484001ab1cbd7729c6bb55257a0b3b1f98dd1670db81e8a70','e121950e9b37fd15bedb861dcf87057e5f815f0d8d9b883ae820ecccf51a73f7','f335364315c33422c1a212fd4c4fdc28a2a3776c52082d923fb7bb19fb09e314')}
        }
    }
    'f5f8344605794f7667869c2980e5bcaddac7ddbb6abfacbe1679f5bcba5ba882' = @{
        Arch='sm86'; Pairs=@{'f5f8344605794f7667869c2980e5bcaddac7ddbb6abfacbe1679f5bcba5ba882'='c9cb782d5c849898675bb73f8e80926c7515911b1b2eecd8c1aeb4e7a0da3f80'; '4157bd92f55d2e20ddbc2b41b4acb6ae39ea467f89bd11184f82a05344f4e9d2'='feadd99e9801f637b04242d2cab024979b60cda7a7aca074a8c039f37a9bd67e'; '515b210b8a7edc3f6db732aec2c5eacf176d5cd2412de1b79bd1ffd4e8158ebc'='d76c1074de1c7cae55363d9107fac1c76ff3952773ebe87424764cca657ef4dc'; '3306557f7746331c56f329fd65e4ae0fed18bd73c520027699415a0de5f8c9a9'='e7945e1e9e10f9efbe549dc01ea353e5133267458f360e10b2a7d9650f248851'}; Files=@{
            'Ask-Muse.ps1' = @{Entry='sm86/Ask-Muse.ps1'; Hash='7339136ad1c64bc9463119112b1262813798ffe307b669533c28a4daeb1561f8'; From=@('-','7339136ad1c64bc9463119112b1262813798ffe307b669533c28a4daeb1561f8')}
            'NOTICE' = @{Entry='shared/NOTICE'; Hash='217cbad7e2e76ce57e68f94f471851103407951b9f229877f0073bedcad15f99'; From=@('a35218cdddbb0391e6c81b8ada09821173676036d18edc399a972dfec705e15c')}
            'WEB_SEARCH.md' = @{Entry='shared/WEB_SEARCH.md'; Hash='5d7409851d7223caeb6679c33840b18156241c77554e2e966eec98109ea87772'; From=@('-','020060a6417ba80697260c9a4787ae25f482e006ce8aaf1ab738a1355922fbac','03e3d7aeb463298fe049c54acab64be19e849dbfd897a0ae410a4e522854fbcc','1133f70c7908241e994d347b2e1a6336f95cdd2ed840d9400fe68509f3324c49','3914c0b6f0e792ad72a66ea69396faabe3914b6eb20ba14b07e88dd106744b57','5f39953e3a19d67077ac299845063caf40004f4c60c5ffc4f115a735867090d1','6db8631425501aecdad55d38609c6383d152ade72caca96124c7efb8b8e17611','b1b8f41ea8a5547df018aacc0943c8a77fbdc8e00f65ec2e8e309d744c41753c','ee84d8aa12bb583ef8fe87028b7391a87c4105a01113934f2dc5d04249166dbf')}
            'sakpung_muse_http_server.py' = @{Entry='shared/sakpung_muse_http_server.py'; Hash='a2caf0cec3025952e3fd37142fa8e833c1010054c3770114e4339374b06d98b2'; From=@('039b50f35c85f7000e5c09b6ae446e938f70e8ae7793751e61b2b36c3f4ce5c3','4e3cec8e0a5cb46e236eca35d7a7f60bacac1028e39a9bb1099b3fc2707ba985','5999deff12e544ae3bb8eee276a8af7ae30ba2321a3421ea57e2d2a4023e30b6','623fcda78fc967e11e91bd8d3db33d33208539c61943d1531e3f494e6749af47','821ea9ad9a2590b1fc9c2a656d929aecfd437bd1a5907f0524b4cdac59ee39e5','8ea03c8bc49ea146da4c4f3ef611a5249244678263c265cb21eff0d0d06fe0dd','c218793bb642fc089031f7a2f4b65ecdb6fcf8c31f6d0b7f7ebc74cd6a8ac326','c450eb73dc73424b2b0d39ab71678acf286781289ebb4f11e0f7f50f1edd7b96','f2ce61e03583623f8dcecd1b7e7fe013d1f3edb464efd243f47de7077e61fdb4')}
            'sakpung_muse_server.exe' = @{Entry='sm86/sakpung_muse_server.exe'; Hash='3306557f7746331c56f329fd65e4ae0fed18bd73c520027699415a0de5f8c9a9'; From=@('4157bd92f55d2e20ddbc2b41b4acb6ae39ea467f89bd11184f82a05344f4e9d2','515b210b8a7edc3f6db732aec2c5eacf176d5cd2412de1b79bd1ffd4e8158ebc','f5f8344605794f7667869c2980e5bcaddac7ddbb6abfacbe1679f5bcba5ba882')}
            'sakpung_muse_server_dma.exe' = @{Entry='sm86/sakpung_muse_server_dma.exe'; Hash='e7945e1e9e10f9efbe549dc01ea353e5133267458f360e10b2a7d9650f248851'; From=@('c9cb782d5c849898675bb73f8e80926c7515911b1b2eecd8c1aeb4e7a0da3f80','d76c1074de1c7cae55363d9107fac1c76ff3952773ebe87424764cca657ef4dc','feadd99e9801f637b04242d2cab024979b60cda7a7aca074a8c039f37a9bd67e')}
            'smoke_muse.py' = @{Entry='shared/smoke_muse.py'; Hash='82b0fb811e067432cdf5da5d4d8ad3f4d2e24878977270208809018a162ea1a4'; From=@('-','3376ba93413347aabe335403aed5124fcf5c813e6e8a02cd3f83747b2a2a7c36','456c0e45b0071c8f4c348cb641b0adf8708a63d2912b78dc55a0b9b7c66b0cfb','672c09c243dbd34ff097bb463ee42d468ba1fd42ab84a7a641e4ae90a3a1ff07','916ba57bf25edf8bfa9a3d017e09505f1087311f19f44843a0e303c18af0bd6d','afd9858ff1f785c6b54a682c8f7a8beb7cf1bd5833763c8aad4a522652dae5b1','c829ba95d7791da3b3d5d7912f6e4d964ed567efe5f7ffc560c38e4968386add','f67448d58303828404d474a2600d648408abed92ac2309cc5570e0d83a0fff56')}
            'start_12gb_c1.ps1' = @{Entry='sm86/start_12gb_c1.ps1'; Hash='b776327b6045af0fb3a5cae3caa61b8414aa6672ac9ed616719a0c6d3f56de05'; From=@('3c3c8f1c54b1fcafa609d97547b9e75d092bad4d12b9ead41c9a2f812b999c23','4c7418dae1aee3be78f5ef54547336457fd673a6e05e3651f253aa2e6dc5d5a2','e1b4fdad60c99c32e8ac9f48d480ca556865d5ee1cb466a91ba630fda754a461','e2f306687dc2d5a409ed92cc4f98f1d01738e2b0b8930f038e8573c8ce09b056','e6053b704313edc11352a2339921bdb5ab2f89be57c243a74265ff06b1fb33d1','f58fee6bd3c60d0a230ea78637c2e1933e9bd9f07698d5194ab3992e5b01938c')}
            'start_3090.ps1' = @{Entry='sm86/start_3090.ps1'; Hash='d6edf67d74cbaca6d2d4e2919d72284017a7211f891a3e9b77104e8a4d2a10a6'; From=@('3483740bdc7e74e487897b7bf4216f8ede02660e75e68ec56d16893cd04fdb66','54fdc1cfaf7aea7bc88879ab73452e5a1fbb6706a19d274b56fa1cd31bad81a6','852794de91e4a965cd6ab28770fb5ab9c66d78b452114a4914bc4d4d51c15d91','9fe3d5451f4858423b79f61315edade987ca01b9082c48194136d72435e1db30','ce689e59b7ec3259f0594376c5942bbd04d0e805b196faca864c203dd5f98747','f230a2c39a589356cd9023c3a1571551131313476a937c99fc3c6aaf268f6077')}
            'test_search.py' = @{Entry='shared/test_search.py'; Hash='3307bc4063636414c79178f243b6c80c7681d244fb4778d5a5912a59f9596725'; From=@('-','24d37bfdef2abdf914653b92d2637a452c33b83220a9ca44d68c1acafa7b8742')}
            'test_tool_loop.py' = @{Entry='shared/test_tool_loop.py'; Hash='abb79582606a9dd4346ede89bd48a45370eee8b0c1dfd5048d166a899b232e5a'; From=@('-','027f88c4b4cb64aa60d10148ee9757ce9dd4c6a2cd5cf1e92008461742c225c5','138b19b35414d11ad5d866518a4d6aa63b0e252f1b6d734eb9567fd59584e7ee','53f14e282810942b505afef9c2e81b387f3d5325e6283907e5436aa3f15019ad','5f82de191041dd2484001ab1cbd7729c6bb55257a0b3b1f98dd1670db81e8a70','e121950e9b37fd15bedb861dcf87057e5f815f0d8d9b883ae820ecccf51a73f7','f335364315c33422c1a212fd4c4fdc28a2a3776c52082d923fb7bb19fb09e314')}
        }
    }
}
foreach ($key in @($builds.Keys)) {
    $record = $builds[$key]
    foreach ($worker in $record.Pairs.Keys) { $builds[$worker] = $record }
}

function Assert-MuseRegularPath([string]$FilePath) {
    if (Test-Path -LiteralPath $FilePath) {
        $item = Get-Item -LiteralPath $FilePath -Force
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "Linked paths cannot be patched in place. Check $FilePath"
        }
    }
}
function Get-MuseDigest([string]$FilePath) {
    if (-not (Test-Path -LiteralPath $FilePath)) { return '-' }
    Assert-MuseRegularPath $FilePath
    if (-not [IO.File]::Exists($FilePath)) { throw "Expected a file at $FilePath" }
    return (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
}
function Confirm-MuseStopped {
    $query = "Name='sakpung_muse_server.exe' OR Name='sakpung_muse_server_dma.exe' OR Name='python.exe' OR Name='pythonw.exe'"
    foreach ($p in Get-CimInstance -ClassName Win32_Process -Filter $query -Property Name,ExecutablePath,CommandLine) {
        if ($p.Name -like 'sakpung_muse_server*.exe') {
            if (-not $p.ExecutablePath -or [IO.Path]::GetDirectoryName($p.ExecutablePath) -eq $root) {
                throw "Stop the Muse server first, then run the same command again. No process was stopped."
            }
        } elseif ($p.CommandLine -and $p.CommandLine.Replace('/','\').IndexOf((Join-Path $root $bridge), [StringComparison]::OrdinalIgnoreCase) -ge 0) {
            throw 'Stop this Muse Python bridge before patching. No process was stopped.'
        }
    }
}
function Get-MusePatchFiles($Changes) {
    $payload = Join-Path $PSScriptRoot 'payload'
    $archive = $null
    $result = @{}
    try {
        if (-not (Test-Path -LiteralPath $payload -PathType Container)) {
            Add-Type -AssemblyName System.IO.Compression
            $ProgressPreference = 'SilentlyContinue'
            $bundle = "sakpung-muse-$release-win64-$($info.Arch)"
            $response = Invoke-WebRequest -UseBasicParsing -Uri "$sourceBase/$bundle.zip?build=$build" -TimeoutSec 180
            $archive = [IO.Compression.ZipArchive]::new($response.RawContentStream, [IO.Compression.ZipArchiveMode]::Read)
        }
        foreach ($change in $Changes) {
            $name = $change.Name
            $rel = $profileFiles[$name].Entry
            if ($null -eq $archive) {
                $file = Join-Path $payload $rel
                Assert-MuseRegularPath $file
                $bytes = [IO.File]::ReadAllBytes($file)
            } else {
                $member = $archive.GetEntry("$bundle/$name")
                $cap = if ($name -like '*.exe') { 32MB } else { 1MB }
                if (-not $member -or $member.Length -gt $cap) { throw "Invalid patch member $name" }
                $inputStream = $member.Open()
                $destStream = [IO.MemoryStream]::new()
                try {
                    $inputStream.CopyTo($destStream)
                    $bytes = $destStream.ToArray()
                } finally {
                    $inputStream.Dispose()
                    $destStream.Dispose()
                }
            }
            $sha = [Security.Cryptography.SHA256]::Create()
            try { $digest = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','') }
            finally { $sha.Dispose() }
            if ($digest -ne $change.After) { throw "Patch checksum mismatch for $name. Nothing was installed." }
            $result[$name] = $bytes
        }
        return $result
    } finally {
        if ($archive) { $archive.Dispose() }
    }
}

function Restore-MuseSnapshot([string]$Folder, [switch]$Preview) {
    Assert-MuseRegularPath $Folder
    $record = Join-Path $Folder 'changes.json'
    Assert-MuseRegularPath $record
    $data = [IO.File]::ReadAllText($record) | ConvertFrom-Json
    if (!$builds.ContainsKey([string]$data.Worker) -or $builds[$data.Worker].Arch -ne $info.Arch -or $data.InstallDir -ne $root -or $data.Build -ne $build) {
        throw 'Backup belongs to a different runtime or patch.'
    }
    $restore = @()
    $seen = @{}
    foreach ($c in $data.Changes) {
        $n = $c.Name
        if ($n -isnot [string] -or -not $profileFiles.ContainsKey($n) -or $seen.ContainsKey($n)) {
            throw 'Backup contains an unexpected entry.'
        }
        $seen[$n] = $true
        $spec = $profileFiles[$n]
        if ($c.After -isnot [string] -or $c.Before -isnot [string] -or $c.After -ne $spec.Hash -or $spec.From -notcontains $c.Before) {
            throw "Backup metadata mismatch for $n"
        }
        $current = Get-MuseDigest (Join-Path $root $n)
        if ($current -eq $c.Before) { continue }
        if ($current -ne $c.After) { throw "File changed after patch. Keeping your copy of $n." }
        if ($c.Before -ne '-' -and (Get-MuseDigest (Join-Path $Folder $n)) -ne $c.Before) {
            throw "Backup checksum mismatch for $n"
        }
        $restore += $c
    }
    if ($Preview) {
        return [pscustomobject]@{Status='Rollback planned';Runtime=$root;Files=$restore.Count;Backup=$Folder}
    }
    foreach ($c in $restore) {
        $n = $c.Name
        $file = Join-Path $root $n
        if ((Get-MuseDigest $file) -ne $c.After) { throw "File changed during rollback. Keeping $n." }
        $saved = Join-Path $Folder ('u-' + [IO.Path]::GetRandomFileName())
        if ($c.Before -eq '-') {
            [IO.File]::Move($file, $saved)
        } else {
            $tempFile = Join-Path $Folder ('r-' + [IO.Path]::GetRandomFileName())
            [IO.File]::Copy((Join-Path $Folder $n), $tempFile)
            [IO.File]::Replace($tempFile, $file, $saved)
        }
        if ((Get-MuseDigest $file) -ne $c.Before) { throw "Restore verification failed for $n" }
    }
    [IO.File]::WriteAllText((Join-Path $Folder 'restored.txt'), $build)
    return [pscustomobject]@{Status='Restored';Runtime=$root;Files=$restore.Count;Backup=$Folder}
}

if (!$InstallDir) {
    $candidates = @($PSScriptRoot, (Get-Location).Path)
    if ((Split-Path -Leaf $PSScriptRoot) -eq 'MuseUpdate') { $candidates += Split-Path -Parent $PSScriptRoot }
    $hits = @($candidates | Sort-Object -Unique | Where-Object {
        [IO.File]::Exists((Join-Path $_ $exe)) -and [IO.File]::Exists((Join-Path $_ $bridge))
    })
    if ($hits.Count -ne 1) { throw 'Specify -InstallDir with the runtime folder containing sakpung_muse_http_server.py and sakpung_muse_server.exe.' }
    $InstallDir = $hits[0]
}
$root = (Get-Item -LiteralPath $InstallDir -Force).FullName
Assert-MuseRegularPath $root
$workerHash = Get-MuseDigest (Join-Path $root $exe)
if (-not $builds.ContainsKey($workerHash)) {
    throw 'Unrecognized GPU runtime. Use the full Windows archive in a new folder and reuse your model directory.'
}
$info = $builds[$workerHash]
$profileFiles = $info.Files
$dmaName = 'sakpung_muse_server_dma.exe'
$dmaHash = Get-MuseDigest (Join-Path $root $dmaName)
$expectedDma = $info.Pairs[$workerHash]
# A power cut between executable replacements can leave a mixed pair.
# Recovery accepts only a known pair from the same architecture and a valid snapshot.
if ($dmaHash -ne $expectedDma -and !($Rollback -and $dmaHash -in @($info.Pairs.Values))) {
    throw 'Mixed or incomplete GPU runtime. Use the full archive in a new folder.'
}
$backups = Join-Path $root '.muse-backups'
Assert-MuseRegularPath $backups
$lock = $null
try {
    if (-not $PlanOnly) {
        $lockPath = Join-Path $root '.muse-update.lock'
        $lock = [IO.FileStream]::new($lockPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite,
                                    [IO.FileShare]::None, 4096, [IO.FileOptions]::DeleteOnClose)
    }
    $history = @()
    if (Test-Path -LiteralPath $backups -PathType Container) {
        $history = @(Get-ChildItem -LiteralPath $backups -Directory -Filter 'v037-*' | Where-Object {
            [IO.File]::Exists((Join-Path $_.FullName 'changes.json')) -and -not [IO.File]::Exists((Join-Path $_.FullName 'restored.txt'))
        } | Sort-Object Name -Descending)
    }
    if ($Rollback) {
        if (!$history.Count) { throw 'There is no pending or applied patch to roll back.' }
        if (-not $PlanOnly) { Confirm-MuseStopped }
        Restore-MuseSnapshot $history[0].FullName -Preview:$PlanOnly
        return
    }
    if ($history.Count -gt 0 -and -not [IO.File]::Exists((Join-Path $history[0].FullName 'applied.txt'))) {
        throw 'An earlier patch was interrupted. Run this same script with -Rollback first.'
    }
    $changes = @()
    foreach ($n in ($profileFiles.Keys | Sort-Object)) {
        $spec = $profileFiles[$n]
        $hash = Get-MuseDigest (Join-Path $root $n)
        if ($hash -eq $spec.Hash) { continue }
        if ($spec.From -notcontains $hash) {
            if ($n -like 'start_*.ps1' -and $hash -ne '-') {
                Write-Warning "Preserving custom launcher $n. Check its options before restarting."
                continue
            }
            throw "Unrecognized or modified file $n. Kept your files intact. Use the full Windows ZIP side by side."
        }
        $changes += [pscustomobject]@{Name=$n;Before=$hash;After=$spec.Hash}
    }
    $report = [ordered]@{Runtime=$root;Architecture=$info.Arch;Version=$release;Build=$build;Files=$changes.Count;Status='Planned'}
    if (!$changes.Count) { $report.Status='Already current' }
    if ($PlanOnly -or !$changes.Count) { return [pscustomobject]$report }
    Confirm-MuseStopped
    $patch = Get-MusePatchFiles $changes
    $folder = Join-Path $backups ('v037-' + (Get-Date -Format 'yyyyMMddHHmmssfff') + '-' + [guid]::NewGuid().ToString('N').Substring(0,8))
    if ($folder.Length + 39 -gt 259) { throw 'This installation path is too long for a safe Windows PowerShell rollback. Use a shorter local path.' }
    [void][IO.Directory]::CreateDirectory($folder)
    foreach ($c in $changes) {
        $file = Join-Path $root $c.Name
        if ((Get-MuseDigest $file) -ne $c.Before) { throw "File changed during preparation. Kept $file." }
        if ($c.Before -ne '-') {
            $backupFile = Join-Path $folder $c.Name
            [IO.File]::Copy($file, $backupFile)
            if ((Get-MuseDigest $backupFile) -ne $c.Before) { throw "Backup failed for $file" }
        }
        $staged = Join-Path $folder ($c.Name + '.new')
        [IO.File]::WriteAllBytes($staged, $patch[$c.Name])
        if ((Get-MuseDigest $staged) -ne $c.After) { throw "Staging failed for $file" }
    }
    Confirm-MuseStopped
    $meta = [ordered]@{Build=$build;Worker=$workerHash;InstallDir=$root;Changes=$changes}
    [IO.File]::WriteAllText((Join-Path $folder 'changes.json'), ($meta | ConvertTo-Json -Depth 5))
    try {
        foreach ($c in $changes) {
            $file = Join-Path $root $c.Name
            $staged = Join-Path $folder ($c.Name + '.new')
            if ((Get-MuseDigest $file) -ne $c.Before) { throw "Another program changed $file." }
            if ($c.Before -eq '-') { [IO.File]::Move($staged, $file) }
            else { [IO.File]::Replace($staged, $file, (Join-Path $folder ($c.Name + '.original'))) }
            if ((Get-MuseDigest $file) -ne $c.After) { throw "Verification failed for $file." }
        }
        [IO.File]::WriteAllText((Join-Path $folder 'applied.txt'), $build)
    } catch {
        $failure = $_.Exception.Message
        $null = Restore-MuseSnapshot $folder
        throw "Patch failed and was rolled back. $failure"
    }
    $report.Status='Patched'
    $report.Backup=$folder
    [pscustomobject]$report
    Write-Host 'Restart with your previous command and settings. Check /health for bridge_build 20270102.23.'
    Write-Host 'With the default local server, run python smoke_muse.py --port 8765. Use -Rollback with the server stopped to undo.'
} finally {
    if ($null -ne $lock) { $lock.Dispose() }
}

