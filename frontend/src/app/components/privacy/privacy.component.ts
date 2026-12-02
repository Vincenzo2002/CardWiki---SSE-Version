import { Component, OnInit } from '@angular/core';
import { TitleService } from 'src/app/services/title.service';

@Component({
  selector: 'app-privacy',
  templateUrl: './privacy.component.html',
})
export class PrivacyComponent implements OnInit {
  readonly issuesUrl =
    'https://github.com/Vincenzo2002/CardWiki---SSE-Version/issues';

  constructor(private titleService: TitleService) {}

  ngOnInit(): void {
    this.titleService.setTitle('Privacy', 'Privacy notice');
  }
}
