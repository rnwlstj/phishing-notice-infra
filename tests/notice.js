import http from 'k6/http';
import { Rate } from 'k6/metrics';

const noticeErrors = new Rate('notice_errors');
const target = __ENV.TARGET_URL;
const version = __ENV.EXPECTED_VERSION || 'v4';
if (!target) throw new Error('Set TARGET_URL to your own deployed notice URL');

export const options = {
  scenarios: {
    notice: {
      executor: 'constant-arrival-rate',
      rate: Number(__ENV.RPS || 1),
      timeUnit: '1s',
      duration: '30s',
      preAllocatedVUs: 5,
      maxVUs: 20,
    },
  },
  summaryTrendStats: ['avg', 'med', 'p(95)', 'max'],
};

export default function () {
  const response = http.get(target, {
    timeout: '5s',
  });

  noticeErrors.add(
    response.status !== 200 ||
    !response.body ||
    !response.body.includes(' ' + version + '</p>')
  );
}
